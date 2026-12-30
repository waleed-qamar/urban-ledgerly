import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ledgerly/core/theme/app_colors.dart';
import 'package:ledgerly/features/auth/presentation/provider/current_employee_provider.dart';
import 'package:ledgerly/features/client/domain/entities/client_entity.dart';
import 'package:ledgerly/features/orders/domain/entities/supplier_entity.dart';
import 'package:ledgerly/features/orders/presentation/providers/supplier_providers.dart';
import 'package:ledgerly/features/products/domain/entities/product_entity.dart';
import 'package:ledgerly/features/products/domain/entities/product_set_entity.dart';
import 'package:ledgerly/features/products/presentation/providers/product_providers.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:ledgerly/features/quotations/presentation/pages/add_quotation_dialog.dart';
import 'package:ledgerly/features/quotations/presentation/providers/quotation_providers.dart';
import 'package:ledgerly/features/quotations/presentation/widgets/quotation_view_dialog.dart';
import 'package:ledgerly/features/quotations/utils/quotation_pdf_generator.dart';

class ClientQuotationsPage extends ConsumerStatefulWidget {
  final ClientEntity client;

  const ClientQuotationsPage({super.key, required this.client});

  @override
  ConsumerState<ClientQuotationsPage> createState() =>
      _ClientQuotationsPageState();
}

class _ClientQuotationsPageState extends ConsumerState<ClientQuotationsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static String _fmtPrice(double value) {
    if (value == value.roundToDouble()) {
      return NumberFormat.decimalPattern('en_IN').format(value.toInt());
    }
    return NumberFormat('#,##,##0.00', 'en_IN').format(value);
  }

  Future<void> _confirmDelete(QuotationEntity quotation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Quotation'),
        content: Text(
          'Are you sure you want to delete Quotation QT-${quotation.id ?? ''}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorBackground,
              foregroundColor: AppColors.textWhite,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || quotation.id == null) return;

    try {
      await ref.read(quotationRepositoryProvider).deleteQuotation(quotation.id!);
      ref.invalidate(getAllQuotationsProvider);
      ref.invalidate(getQuotationsByClientProvider(widget.client.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Quotation deleted'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete quotation: $e'),
            backgroundColor: AppColors.errorBackground,
          ),
        );
      }
    }
  }

  Future<void> _printQuotation(
    QuotationEntity quotation,
    Map<int, ProductEntity> productMap,
    Map<int, ProductSetEntity> setMap,
    SupplierEntity? supplier,
  ) async {
    try {
      await QuotationPdfGenerator.printQuotation(
        quotation: quotation,
        products: productMap,
        sets: setMap,
        client: widget.client,
        supplier: supplier,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to print PDF: $e'),
            backgroundColor: AppColors.errorBackground,
          ),
        );
      }
    }
  }

  Future<void> _saveQuotationPdf(
    QuotationEntity quotation,
    Map<int, ProductEntity> productMap,
    Map<int, ProductSetEntity> setMap,
    SupplierEntity? supplier,
  ) async {
    try {
      await QuotationPdfGenerator.saveQuotationPdf(
        quotation: quotation,
        products: productMap,
        sets: setMap,
        client: widget.client,
        supplier: supplier,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Quotation PDF saved'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save PDF: $e'),
            backgroundColor: AppColors.errorBackground,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quotationsAsync = ref.watch(
      getQuotationsByClientProvider(widget.client.id),
    );
    final productsAsync = ref.watch(getAllProductsProvider);
    final setsAsync = ref.watch(getAllProductSetsProvider);
    final suppliersAsync = ref.watch(getAllSuppliersProvider);

    final canCreate = ref.watch(hasPermissionProvider('quotations.create'));
    final canUpdate = ref.watch(hasPermissionProvider('quotations.update'));
    final canDelete = ref.watch(hasPermissionProvider('quotations.delete'));

    final productMap = <int, ProductEntity>{
      for (final p in productsAsync.value ?? const <ProductEntity>[]) p.id: p,
    };
    final setMap = <int, ProductSetEntity>{
      for (final s in setsAsync.value ?? const <ProductSetEntity>[])
        if (s.setId != null) s.setId!: s,
    };
    final supplierMap = <int, SupplierEntity>{
      for (final s in suppliersAsync.value ?? const <SupplierEntity>[])
        if (s.id != null) s.id!: s,
    };

    return Scaffold(
      backgroundColor: AppColors.textWhite,
      body: Padding(
        padding: const EdgeInsets.all(36.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header with Back Button & Client Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: 'Back to Quotations',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.lightBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: AppColors.dividerColor),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.client.clientName,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBlack,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          if (widget.client.department.isNotEmpty)
                            _infoChip(
                              Icons.apartment_outlined,
                              widget.client.department,
                            ),
                          if (widget.client.contactNumber.isNotEmpty)
                            _infoChip(
                              Icons.phone_outlined,
                              widget.client.contactNumber,
                            ),
                          if (widget.client.clientAddress.isNotEmpty)
                            _infoChip(
                              Icons.location_on_outlined,
                              widget.client.clientAddress,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (canCreate)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textWhite,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AddQuotationDialog(
                          initialClientId: widget.client.id,
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('New Quotation'),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Search within this client's quotations
            TextField(
              controller: _searchController,
              onChanged: (value) =>
                  setState(() => _searchQuery = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search by quotation #, product name, or notes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quotations List
            Expanded(
              child: quotationsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Text(
                    'Failed to load quotations: $err',
                    style: const TextStyle(color: AppColors.errorText),
                  ),
                ),
                data: (quotations) {
                  final filtered = _searchQuery.isEmpty
                      ? quotations
                      : quotations.where((q) {
                          final idMatch = 'qt-${q.id ?? ''}'
                              .toLowerCase()
                              .contains(_searchQuery);
                          final notesMatch = (q.notes ?? '')
                              .toLowerCase()
                              .contains(_searchQuery);
                          final productMatch = q.items.any((item) {
                            final name = item.isSet
                                ? (setMap[item.setId]?.name ?? '')
                                : (productMap[item.productId]?.name ?? '');
                            return name.toLowerCase().contains(_searchQuery);
                          });
                          return idMatch || notesMatch || productMatch;
                        }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.request_quote_outlined,
                            size: 56,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            quotations.isEmpty
                                ? 'No quotations saved for this client yet.'
                                : 'No matching quotations found.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final q = filtered[index];
                      final supplier = q.supplierId != null
                          ? supplierMap[q.supplierId!]
                          : null;

                      return _QuotationCard(
                        quotation: q,
                        supplier: supplier,
                        productMap: productMap,
                        setMap: setMap,
                        formatPrice: _fmtPrice,
                        canUpdate: canUpdate,
                        canDelete: canDelete,
                        onView: () {
                          showDialog(
                            context: context,
                            builder: (_) => QuotationViewDialog(
                              quotation: q,
                              client: widget.client,
                              supplier: supplier,
                              products: productMap,
                              sets: setMap,
                            ),
                          );
                        },
                        onEdit: () {
                          showDialog(
                            context: context,
                            builder: (_) => AddQuotationDialog(quotation: q),
                          );
                        },
                        onDelete: () => _confirmDelete(q),
                        onPrint: () =>
                            _printQuotation(q, productMap, setMap, supplier),
                        onSavePdf: () =>
                            _saveQuotationPdf(q, productMap, setMap, supplier),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.grey.shade600),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
        ),
      ],
    );
  }
}

class _QuotationCard extends StatelessWidget {
  final QuotationEntity quotation;
  final SupplierEntity? supplier;
  final Map<int, ProductEntity> productMap;
  final Map<int, ProductSetEntity> setMap;
  final String Function(double) formatPrice;
  final bool canUpdate;
  final bool canDelete;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPrint;
  final VoidCallback onSavePdf;

  const _QuotationCard({
    required this.quotation,
    required this.supplier,
    required this.productMap,
    required this.setMap,
    required this.formatPrice,
    required this.canUpdate,
    required this.canDelete,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
    required this.onPrint,
    required this.onSavePdf,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onView,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.textWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: ID, Date, Supplier, Actions
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'QT-${quotation.id ?? ''}',
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  DateFormat('dd MMM yyyy').format(quotation.quotationDate),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (supplier != null) ...[
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.indicatorBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      supplier!.name,
                      style: TextStyle(
                        color: AppColors.indicatorText,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  tooltip: 'View Details',
                  onPressed: onView,
                  icon: const Icon(Icons.visibility_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Print / Preview PDF',
                  onPressed: onPrint,
                  icon: const Icon(Icons.print_outlined, size: 20),
                  color: AppColors.primary,
                ),
                IconButton(
                  tooltip: 'Save PDF',
                  onPressed: onSavePdf,
                  icon: const Icon(Icons.download_outlined, size: 20),
                  color: AppColors.primaryDark,
                ),
                if (canUpdate)
                  IconButton(
                    tooltip: 'Edit',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                if (canDelete)
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: AppColors.errorBackground,
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Quoted Products & Sets Preview Chips
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: quotation.items.map((item) {
                final itemName = item.isSet
                    ? (setMap[item.setId]?.name ?? 'Set #${item.setId ?? ''}')
                    : (productMap[item.productId]?.name ??
                        'Product #${item.productId ?? ''}');
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.dividerColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.isSet) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryDark.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'SET',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        itemName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'PKR ${formatPrice(item.price)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 12),
            // Terms summary pills
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _termBadge('WHT', quotation.whtIncluded),
                _termBadge('GST', quotation.gstIncluded),
                _termBadge('Transportation', quotation.transportationIncluded),
              ],
            ),

            if (quotation.notes != null &&
                quotation.notes!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                quotation.notes!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _termBadge(String label, bool included) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: included
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: included
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.dividerColor,
        ),
      ),
      child: Text(
        '$label: ${included ? 'Included' : 'Not Included'}',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: included ? AppColors.primary : Colors.grey.shade700,
        ),
      ),
    );
  }
}
