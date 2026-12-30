-- ===============================================================
-- LEDGERLY: QUOTATIONS MODULE MIGRATION
-- ===============================================================
-- Run this in the Supabase SQL Editor.
-- Creates:
--   1. `quotations` and `quotation_items` tables + indexes
--   2. RBAC permissions (`quotations.create/read/update/delete`)
--      granted to `master`, `HOD` (case-insensitive), and `ali`
--   3. Row Level Security (RLS) policies on both tables
--   4. Audit log triggers (if `log_audit_event()` is installed)
-- ===============================================================

BEGIN;

-- ===============================================================
-- SECTION 1: TABLES & INDEXES
-- ===============================================================

CREATE TABLE IF NOT EXISTS quotations (
    id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL REFERENCES clients(id),
    supplier_id BIGINT REFERENCES suppliers(id),
    quotation_date DATE NOT NULL DEFAULT CURRENT_DATE,
    wht_included BOOLEAN NOT NULL DEFAULT FALSE,
    gst_included BOOLEAN NOT NULL DEFAULT FALSE,
    transportation_included BOOLEAN NOT NULL DEFAULT FALSE,
    notes TEXT,
    created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Safe upgrade path if quotations table already exists without term columns
ALTER TABLE quotations
    ADD COLUMN IF NOT EXISTS wht_included BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE quotations
    ADD COLUMN IF NOT EXISTS gst_included BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE quotations
    ADD COLUMN IF NOT EXISTS transportation_included BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS quotation_items (
    id BIGSERIAL PRIMARY KEY,
    quotation_id BIGINT NOT NULL REFERENCES quotations(id) ON DELETE CASCADE,
    product_id BIGINT REFERENCES products(id),
    set_id BIGINT REFERENCES product_sets(set_id),
    is_set BOOLEAN NOT NULL DEFAULT FALSE,
    price NUMERIC NOT NULL CHECK (price >= 0),
    CONSTRAINT quotation_items_product_or_set_chk
        CHECK (
            (is_set = FALSE AND product_id IS NOT NULL)
            OR (is_set = TRUE AND set_id IS NOT NULL)
        )
);

-- Safe upgrade path if quotation_items was already created without set support
ALTER TABLE quotation_items ALTER COLUMN product_id DROP NOT NULL;
ALTER TABLE quotation_items
    ADD COLUMN IF NOT EXISTS set_id BIGINT REFERENCES product_sets(set_id);
ALTER TABLE quotation_items
    ADD COLUMN IF NOT EXISTS is_set BOOLEAN NOT NULL DEFAULT FALSE;
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'quotation_items_product_or_set_chk'
    ) THEN
        ALTER TABLE quotation_items
            ADD CONSTRAINT quotation_items_product_or_set_chk
            CHECK (
                (is_set = FALSE AND product_id IS NOT NULL)
                OR (is_set = TRUE AND set_id IS NOT NULL)
            );
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_quotations_client_id
    ON quotations(client_id);

CREATE INDEX IF NOT EXISTS idx_quotations_date_desc
    ON quotations(quotation_date DESC, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_quotation_items_quotation_id
    ON quotation_items(quotation_id);

CREATE INDEX IF NOT EXISTS idx_quotation_items_product_id
    ON quotation_items(product_id);

CREATE INDEX IF NOT EXISTS idx_quotation_items_set_id
    ON quotation_items(set_id);

-- Auto-update updated_at on quotations
CREATE OR REPLACE FUNCTION set_quotations_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_quotations_updated_at ON quotations;
CREATE TRIGGER trg_quotations_updated_at
    BEFORE UPDATE ON quotations
    FOR EACH ROW
    EXECUTE FUNCTION set_quotations_updated_at();

-- ===============================================================
-- SECTION 2: RBAC PERMISSIONS (master + HOD + ali)
-- ===============================================================

INSERT INTO permissions (module, action, description) VALUES
    ('quotations', 'create', 'Create quotations'),
    ('quotations', 'read',   'View quotations'),
    ('quotations', 'update', 'Edit quotations'),
    ('quotations', 'delete', 'Delete quotations')
ON CONFLICT (key) DO NOTHING;

-- Grant quotations.* permissions to master, HOD (case-insensitive), and ali
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.module = 'quotations'
WHERE LOWER(TRIM(r.name)) IN ('master', 'hod', 'ali')
ON CONFLICT DO NOTHING;

-- ===============================================================
-- SECTION 3: ROW LEVEL SECURITY (RLS)
-- ===============================================================

ALTER TABLE quotations ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotation_items ENABLE ROW LEVEL SECURITY;

-- Drop any pre-existing policies for idempotency
DROP POLICY IF EXISTS "quotations_select" ON quotations;
DROP POLICY IF EXISTS "quotations_insert" ON quotations;
DROP POLICY IF EXISTS "quotations_update" ON quotations;
DROP POLICY IF EXISTS "quotations_delete" ON quotations;

DROP POLICY IF EXISTS "quotation_items_select" ON quotation_items;
DROP POLICY IF EXISTS "quotation_items_insert" ON quotation_items;
DROP POLICY IF EXISTS "quotation_items_update" ON quotation_items;
DROP POLICY IF EXISTS "quotation_items_delete" ON quotation_items;

-- Helper expression: allows users who hold the RBAC permission
-- (which includes master, HOD, ali, and any role granted quotations.* in RBAC)
-- OR active employees whose legacy text role is HOD/master.
CREATE OR REPLACE FUNCTION current_user_can_access_quotations(perm_key TEXT)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT current_user_has_permission(perm_key)
        OR EXISTS (
            SELECT 1
            FROM employees e
            LEFT JOIN roles r ON r.id = e.role_id
            WHERE e.user_id = auth.uid()
              AND e.is_active = TRUE
              AND (
                  LOWER(TRIM(COALESCE(r.name, ''))) IN ('master', 'hod', 'ali')
                  OR LOWER(TRIM(COALESCE(e.role, ''))) IN ('master', 'hod', 'ali')
              )
        );
$$;

-- Policies for quotations
CREATE POLICY "quotations_select" ON quotations
    FOR SELECT TO authenticated
    USING (current_user_can_access_quotations('quotations.read'));

CREATE POLICY "quotations_insert" ON quotations
    FOR INSERT TO authenticated
    WITH CHECK (current_user_can_access_quotations('quotations.create'));

CREATE POLICY "quotations_update" ON quotations
    FOR UPDATE TO authenticated
    USING (current_user_can_access_quotations('quotations.update'))
    WITH CHECK (current_user_can_access_quotations('quotations.update'));

CREATE POLICY "quotations_delete" ON quotations
    FOR DELETE TO authenticated
    USING (current_user_can_access_quotations('quotations.delete'));

-- Policies for quotation_items
CREATE POLICY "quotation_items_select" ON quotation_items
    FOR SELECT TO authenticated
    USING (current_user_can_access_quotations('quotations.read'));

CREATE POLICY "quotation_items_insert" ON quotation_items
    FOR INSERT TO authenticated
    WITH CHECK (current_user_can_access_quotations('quotations.create'));

CREATE POLICY "quotation_items_update" ON quotation_items
    FOR UPDATE TO authenticated
    USING (current_user_can_access_quotations('quotations.update'))
    WITH CHECK (current_user_can_access_quotations('quotations.update'));

CREATE POLICY "quotation_items_delete" ON quotation_items
    FOR DELETE TO authenticated
    USING (current_user_can_access_quotations('quotations.delete'));

-- ===============================================================
-- SECTION 4: AUDIT LOG TRIGGERS
-- ===============================================================

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'log_audit_event') THEN
        DROP TRIGGER IF EXISTS trg_audit_quotations ON quotations;
        CREATE TRIGGER trg_audit_quotations
            AFTER INSERT OR UPDATE OR DELETE ON quotations
            FOR EACH ROW EXECUTE FUNCTION log_audit_event();

        DROP TRIGGER IF EXISTS trg_audit_quotation_items ON quotation_items;
        CREATE TRIGGER trg_audit_quotation_items
            AFTER INSERT OR UPDATE OR DELETE ON quotation_items
            FOR EACH ROW EXECUTE FUNCTION log_audit_event();
    END IF;
END $$;

COMMIT;
