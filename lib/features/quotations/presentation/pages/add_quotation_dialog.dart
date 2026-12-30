import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ledgerly/core/theme/app_colors.dart';
import 'package:ledgerly/core/widgets/searchable_dropdown.dart';
import 'package:ledgerly/features/client/domain/entities/client_entity.dart';
import 'package:ledgerly/features/client/presentation/providers/client_providers.dart';
import 'package:ledgerly/features/orders/domain/entities/supplier_entity.dart';
import 'package:ledgerly/features/orders/presentation/providers/supplier_providers.dart';
import 'package:ledgerly/features/products/domain/entities/product_entity.dart';
import 'package:ledgerly/features/products/domain/entities/product_set_entity.dart';
import 'package:ledgerly/features/products/presentation/providers/product_providers.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_item_entity.dart';
import 'package:ledgerly/features/quotations/presentation/providers/quotation_providers.dart';

class AddQuotationDialog extends ConsumerStatefulWidget {
  final QuotationEntity? quotation;
  final int? initialClientId;

  const AddQuotationDialog({
    super.key,
    this.quotation,
    this.initialClientId,
  });

  @override
  ConsumerState<AddQuotationDialog> createState() => _AddQuotationDialogState();
}

class _AddQuotationDialogState extends ConsumerState<AddQuotationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _notesController = TextEditingController();

  int? _selectedClientId;
  int? _selectedSupplierId;
  DateTime _quotationDate = DateUtils.dateOnly(DateTime.now());
  bool _whtIncluded = false;
  bool _gstIncluded = false;
  bool _transportationIncluded = false;
  bool _isSubmitting = false;
  String? _validationError;

  final List<_DraftQuotationLine> _lines = [];
  int _nextLineKey = 0;

  @override
  void initState() {
    super.initState();
    final existing = widget.quotation;
    if (existing != null) {
      _selectedClientId = existing.clientId;
      _selectedSupplierId = existing.supplierId;
      _quotationDate = existing.quotationDate;
      _whtIncluded = existing.whtIncluded;
      _gstIncluded = existing.gstIncluded;
      _transportationIncluded = existing.transportationIncluded;
      _notesController.text = existing.notes ?? '';
      for (final item in existing.items) {
        _lines.add(
          _DraftQuotationLine(
            keyId: _nextLineKey++,
            id: item.id,
            isSet: item.isSet,
            productId: item.productId,
            setId: item.setId,
            priceText: _formatInitialPrice(item.price),
          ),
        );
      }
    } else {
      _selectedClientId = widget.initialClientId;
    }

    if (_lines.isEmpty) {
      _lines.add(_DraftQuotationLine(keyId: _nextLineKey++, isSet: false));
    }

    _dateController.text = DateFormat('dd MMM yyyy').format(_quotationDate);
  }

  String _formatInitialPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toInt().toString();
    }
    return price.toString();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _notesController.dispose();
    for (final line in _lines) {
      line.priceController.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _quotationDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _quotationDate = DateUtils.dateOnly(picked);
        _dateController.text = DateFormat('dd MMM yyyy').format(_quotationDate);
      });
    }
  }

  void _addProductLine() {
    setState(() {
      _lines.add(_DraftQuotationLine(keyId: _nextLineKey++, isSet: false));
    });
  }

  void _addSetLine() {
    setState(() {
      _lines.add(_DraftQuotationLine(keyId: _nextLineKey++, isSet: true));
    });
  }

  void _removeLine(int index) {
    if (_lines.length <= 1) return;
    setState(() {
      final removed = _lines.removeAt(index);
      removed.priceController.dispose();
    });
  }

  Future<void> _submit() async {
    setState(() => _validationError = null);

    if (_selectedClientId == null) {
      setState(() => _validationError = 'Please select a client.');
      return;
    }

    final parsedItems = <QuotationItemEntity>[];
    for (var i = 0; i < _lines.length; i++) {
      final line = _lines[i];
      if (line.isSet) {
        if (line.setId == null) {
          setState(
            () => _validationError =
                'Please select a product set for row ${i + 1}.',
          );
          return;
        }
      } else {
        if (line.productId == null) {
          setState(
            () =>
                _validationError = 'Please select a product for row ${i + 1}.',
          );
          return;
        }
      }

      final parsedPrice = double.tryParse(line.priceController.text.trim());
      if (parsedPrice == null || parsedPrice < 0) {
        setState(
          () => _validationError =
              'Please enter a valid price for row ${i + 1}.',
        );
        return;
      }

      parsedItems.add(
        QuotationItemEntity(
          id: line.id,
          isSet: line.isSet,
          productId: line.isSet ? null : line.productId,
          setId: line.isSet ? line.setId : null,
          price: parsedPrice,
        ),
      );
    }

    if (parsedItems.isEmpty) {
      setState(() => _validationError = 'Add at least one product or set.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(quotationRepositoryProvider);
      final entity = QuotationEntity(
        id: widget.quotation?.id,
        clientId: _selectedClientId!,
        supplierId: _selectedSupplierId,
        quotationDate: _quotationDate,
        whtIncluded: _whtIncluded,
        gstIncluded: _gstIncluded,
        transportationIncluded: _transportationIncluded,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        items: parsedItems,
      );

      if (widget.quotation != null) {
        await repo.updateQuotation(entity);
      } else {
        await repo.createQuotation(entity);
      }

      ref.invalidate(getAllQuotationsProvider);
      ref.invalidate(getQuotationsByClientProvider(_selectedClientId!));
      if (widget.quotation != null &&
          widget.quotation!.clientId != _selectedClientId) {
        ref.invalidate(
          getQuotationsByClientProvider(widget.quotation!.clientId),
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.quotation != null
                  ? 'Quotation updated successfully'
                  : 'Quotation saved successfully',
            ),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _validationError = 'Failed to save quotation: $e';
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(getAllClientsProvider);
    final suppliersAsync = ref.watch(getAllSuppliersProvider);
    final productsAsync = ref.watch(getAllProductsProvider);
    final setsAsync = ref.watch(getAllProductSetsProvider);

    return Dialog(
      backgroundColor: AppColors.textWhite,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(
        width: 740,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: clientsAsync.when(
            loading: () => const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => SizedBox(
              height: 220,
              child: Center(
                child: Text(
                  'Unable to load clients: $err',
                  style: const TextStyle(color: AppColors.errorText),
                ),
              ),
            ),
            data: (clients) => suppliersAsync.when(
              loading: () => const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => SizedBox(
                height: 220,
                child: Center(
                  child: Text(
                    'Unable to load companies: $err',
                    style: const TextStyle(color: AppColors.errorText),
                  ),
                ),
              ),
              data: (suppliers) => productsAsync.when(
                loading: () => const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => SizedBox(
                  height: 220,
                  child: Center(
                    child: Text(
                      'Unable to load products: $err',
                      style: const TextStyle(color: AppColors.errorText),
                    ),
                  ),
                ),
                data: (products) => _buildForm(
                  context,
                  clients,
                  suppliers,
                  products,
                  setsAsync.value ?? const <ProductSetEntity>[],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    List<ClientEntity> clients,
    List<SupplierEntity> suppliers,
    List<ProductEntity> products,
    List<ProductSetEntity> productSets,
  ) {
    final isEdit = widget.quotation != null;
    final initialClient = _findClient(clients, _selectedClientId);
    final initialSupplier = _findSupplier(suppliers, _selectedSupplierId);
    final lockClient = !isEdit && widget.initialClientId != null;

    return Form(
      key: _formKey,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dialog Header
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        isEdit ? 'Edit Quotation' : 'New Quotation',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (isEdit && widget.quotation?.id != null) ...[
                        const SizedBox(width: 12),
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
                            'QT-${widget.quotation!.id}',
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Scrollable Form Body
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Client + Date Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: SearchableDropdown<ClientEntity>(
                            items: clients,
                            enabled: !lockClient,
                            labelText: 'Client *',
                            initialText: initialClient?.clientName,
                            prefixIcon: const Icon(Icons.person_outline),
                            displayStringForOption: (c) =>
                                c.department.isNotEmpty
                                    ? '${c.clientName} (${c.department})'
                                    : c.clientName,
                            filter: (c, query) =>
                                c.clientName.toLowerCase().contains(query) ||
                                c.department.toLowerCase().contains(query) ||
                                c.contactNumber.toLowerCase().contains(query),
                            onSelected: (client) {
                              setState(() => _selectedClientId = client.id);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _dateController,
                            readOnly: true,
                            onTap: _pickDate,
                            decoration: const InputDecoration(
                              labelText: 'Quotation Date',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.calendar_today, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Supplier / Company (for PDF letterhead)
                    SearchableDropdown<SupplierEntity>(
                      items: suppliers,
                      labelText: 'Company / Letterhead (for PDF)',
                      initialText: initialSupplier?.name,
                      prefixIcon: const Icon(Icons.business_outlined),
                      displayStringForOption: (s) => s.name,
                      onSelected: (supplier) {
                        setState(() => _selectedSupplierId = supplier.id);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Products & Sets Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Products / Sets & Quoted Prices',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton.icon(
                              onPressed: _addProductLine,
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 18,
                              ),
                              label: const Text('Add Product'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            TextButton.icon(
                              onPressed: _addSetLine,
                              icon: const Icon(
                                Icons.layers_outlined,
                                size: 18,
                              ),
                              label: const Text('Add Set'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Product & Product Set Rows
                    ...List.generate(_lines.length, (index) {
                      final line = _lines[index];
                      final selectedProduct = !line.isSet
                          ? _findProduct(products, line.productId)
                          : null;
                      final selectedSet = line.isSet
                          ? _findSet(productSets, line.setId)
                          : null;

                      return Padding(
                        key: ValueKey(line.keyId),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: line.isSet
                                  ? SearchableDropdown<ProductSetEntity>(
                                      items: productSets,
                                      labelText: 'Product Set ${index + 1} *',
                                      initialText: selectedSet?.name,
                                      prefixIcon: const Icon(
                                        Icons.layers_outlined,
                                        size: 18,
                                      ),
                                      displayStringForOption: (s) => s.name,
                                      filter: (s, query) =>
                                          s.name
                                              .toLowerCase()
                                              .contains(query) ||
                                          (s.description ?? '')
                                              .toLowerCase()
                                              .contains(query),
                                      onSelected: (productSet) {
                                        setState(
                                          () => line.setId = productSet.setId,
                                        );
                                      },
                                    )
                                  : SearchableDropdown<ProductEntity>(
                                      items: products,
                                      labelText: 'Product ${index + 1} *',
                                      initialText: selectedProduct?.name,
                                      displayStringForOption: (p) => p.name,
                                      filter: (p, query) =>
                                          p.name
                                              .toLowerCase()
                                              .contains(query) ||
                                          (p.description ?? '')
                                              .toLowerCase()
                                              .contains(query),
                                      onSelected: (product) {
                                        setState(
                                          () => line.productId = product.id,
                                        );
                                      },
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: line.priceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d{0,2}'),
                                  ),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Price (PKR) *',
                                  border: OutlineInputBorder(),
                                  prefixText: 'Rs. ',
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: IconButton(
                                tooltip: 'Remove row',
                                onPressed: _lines.length > 1
                                    ? () => _removeLine(index)
                                    : null,
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: _lines.length > 1
                                      ? AppColors.errorBackground
                                      : Colors.grey.shade400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 16),
                    // Terms Section
                    const Text(
                      'Terms',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.lightBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.dividerColor),
                      ),
                      child: Column(
                        children: [
                          _buildTermRow(
                            label: '1. WHT',
                            included: _whtIncluded,
                            onChanged: (v) => setState(() => _whtIncluded = v),
                          ),
                          const Divider(height: 18),
                          _buildTermRow(
                            label: '2. GST',
                            included: _gstIncluded,
                            onChanged: (v) => setState(() => _gstIncluded = v),
                          ),
                          const Divider(height: 18),
                          _buildTermRow(
                            label: '3. Transportation',
                            included: _transportationIncluded,
                            onChanged: (v) =>
                                setState(() => _transportationIncluded = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Additional Terms (using existing notes field)
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Additional Terms / Notes (Optional)',
                        hintText:
                            'Anything written here will be added under Terms (one per line)...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),

                    if (_validationError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          _validationError!,
                          style: const TextStyle(
                            color: AppColors.errorText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            // Footer Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(isEdit ? 'Update Quotation' : 'Save Quotation'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermRow({
    required String label,
    required bool included,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChoiceChip(
              label: const Text('Included'),
              selected: included,
              selectedColor: AppColors.primary.withValues(alpha: 0.16),
              labelStyle: TextStyle(
                color: included ? AppColors.primary : Colors.grey.shade700,
                fontWeight: included ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12.5,
              ),
              side: BorderSide(
                color: included ? AppColors.primary : AppColors.dividerColor,
              ),
              onSelected: (_) => onChanged(true),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Not Included'),
              selected: !included,
              selectedColor: Colors.grey.shade200,
              labelStyle: TextStyle(
                color: !included ? AppColors.textBlack87 : Colors.grey.shade600,
                fontWeight: !included ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12.5,
              ),
              side: BorderSide(
                color: !included ? Colors.grey.shade500 : AppColors.dividerColor,
              ),
              onSelected: (_) => onChanged(false),
            ),
          ],
        ),
      ],
    );
  }

  ClientEntity? _findClient(List<ClientEntity> clients, int? id) {
    if (id == null) return null;
    for (final c in clients) {
      if (c.id == id) return c;
    }
    return null;
  }

  SupplierEntity? _findSupplier(List<SupplierEntity> suppliers, int? id) {
    if (id == null) return null;
    for (final s in suppliers) {
      if (s.id == id) return s;
    }
    return null;
  }

  ProductEntity? _findProduct(List<ProductEntity> products, int? id) {
    if (id == null) return null;
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  ProductSetEntity? _findSet(List<ProductSetEntity> sets, int? id) {
    if (id == null) return null;
    for (final s in sets) {
      if (s.setId == id) return s;
    }
    return null;
  }
}

class _DraftQuotationLine {
  final int keyId;
  final int? id;
  final bool isSet;
  int? productId;
  int? setId;
  final TextEditingController priceController;

  _DraftQuotationLine({
    required this.keyId,
    this.id,
    required this.isSet,
    this.productId,
    this.setId,
    String priceText = '',
  }) : priceController = TextEditingController(text: priceText);
}
