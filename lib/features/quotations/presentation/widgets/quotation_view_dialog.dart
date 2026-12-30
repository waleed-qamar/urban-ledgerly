import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ledgerly/core/theme/app_colors.dart';
import 'package:ledgerly/core/widgets/audit_log_list_widget.dart';
import 'package:ledgerly/features/client/domain/entities/client_entity.dart';
import 'package:ledgerly/features/orders/domain/entities/supplier_entity.dart';
import 'package:ledgerly/features/products/domain/entities/product_entity.dart';
import 'package:ledgerly/features/products/domain/entities/product_set_entity.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:ledgerly/features/quotations/utils/quotation_pdf_generator.dart';

class QuotationViewDialog extends StatefulWidget {
  final QuotationEntity quotation;
  final ClientEntity? client;
  final SupplierEntity? supplier;
  final Map<int, ProductEntity> products;
  final Map<int, ProductSetEntity> sets;

  const QuotationViewDialog({
    super.key,
    required this.quotation,
    this.client,
    this.supplier,
    required this.products,
    this.sets = const {},
  });

  @override
  State<QuotationViewDialog> createState() => _QuotationViewDialogState();
}

class _QuotationViewDialogState extends State<QuotationViewDialog> {
  bool _isExporting = false;

  static String _fmtPrice(double value) {
    if (value == value.roundToDouble()) {
      return NumberFormat.decimalPattern('en_IN').format(value.toInt());
    }
    return NumberFormat('#,##,##0.00', 'en_IN').format(value);
  }

  static List<String> _extraTermLines(String? notes) {
    if (notes == null || notes.trim().isEmpty) return const [];
    return notes
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  Future<void> _handlePrint() async {
    setState(() => _isExporting = true);
    try {
      await QuotationPdfGenerator.printQuotation(
        quotation: widget.quotation,
        products: widget.products,
        sets: widget.sets,
        client: widget.client,
        supplier: widget.supplier,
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
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _handleSavePdf() async {
    setState(() => _isExporting = true);
    try {
      await QuotationPdfGenerator.saveQuotationPdf(
        quotation: widget.quotation,
        products: widget.products,
        sets: widget.sets,
        client: widget.client,
        supplier: widget.supplier,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Quotation PDF saved successfully'),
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
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.quotation;
    final extraTerms = _extraTermLines(q.notes);

    return Dialog(
      backgroundColor: AppColors.textWhite,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'QT-${q.id ?? ''}',
                                  style: const TextStyle(
                                    color: AppColors.textWhite,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Quotation Details',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Date: ${DateFormat('dd MMM yyyy').format(q.quotationDate)}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Client & Supplier summary card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.dividerColor),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CLIENT',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.client?.clientName ??
                                  'Client #${q.clientId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            if ((widget.client?.department ?? '').isNotEmpty)
                              Text(
                                widget.client!.department,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            if ((widget.client?.contactNumber ?? '').isNotEmpty)
                              Text(
                                widget.client!.contactNumber,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (widget.supplier != null) ...[
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'COMPANY / LETTERHEAD',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.supplier!.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              if (widget.supplier!.address.isNotEmpty)
                                Text(
                                  widget.supplier!.address,
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Items Table
                Text(
                  'Quoted Products (${q.items.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.dividerColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: const Row(
                          children: [
                            SizedBox(
                              width: 44,
                              child: Text(
                                '#',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Product',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              'Rate / Price (PKR)',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      ...List.generate(q.items.length, (index) {
                        final item = q.items[index];
                        final product = item.isSet
                            ? null
                            : widget.products[item.productId];
                        final productSet = item.isSet
                            ? widget.sets[item.setId]
                            : null;
                        final displayName = item.isSet
                            ? (productSet?.name ?? 'Set #${item.setId ?? ''}')
                            : (product?.name ??
                                'Product #${item.productId ?? ''}');
                        final description = item.isSet
                            ? productSet?.description?.trim()
                            : product?.description?.trim();

                        return Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppColors.dividerColor),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 44,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (item.isSet) ...[
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryDark
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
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
                                          const SizedBox(width: 8),
                                        ],
                                        Expanded(
                                          child: Text(
                                            displayName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (description != null &&
                                        description.isNotEmpty)
                                      Text(
                                        description,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                'PKR ${_fmtPrice(item.price)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                // Terms (WHT, GST, Transportation + additional notes)
                const SizedBox(height: 18),
                const Text(
                  'Terms & Conditions',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _termItem(
                      1,
                      q.whtIncluded
                          ? 'Withholding Tax (WHT) is included in the quoted prices.'
                          : 'Withholding Tax (WHT) is not included in the quoted prices.',
                      included: q.whtIncluded,
                    ),
                    const SizedBox(height: 6),
                    _termItem(
                      2,
                      q.gstIncluded
                          ? 'General Sales Tax (GST) is included in the quoted prices.'
                          : 'General Sales Tax (GST) is not included in the quoted prices.',
                      included: q.gstIncluded,
                    ),
                    const SizedBox(height: 6),
                    _termItem(
                      3,
                      q.transportationIncluded
                          ? 'Transportation charges are included in the quoted prices.'
                          : 'Transportation charges are not included in the quoted prices.',
                      included: q.transportationIncluded,
                    ),
                    ...extraTerms.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _termItem(4 + entry.key, entry.value),
                      );
                    }),
                  ],
                ),

                // Action Buttons (Print & Save PDF)
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isExporting ? null : _handleSavePdf,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.primaryDark),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.download_outlined, size: 18),
                      label: const Text('Save PDF'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isExporting ? null : _handlePrint,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textWhite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.print_outlined, size: 18),
                      label: const Text('Print / Preview PDF'),
                    ),
                  ],
                ),

                if (q.id != null) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 12),
                  AuditLogListWidget(
                    tableName: 'quotations',
                    recordId: q.id.toString(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _termItem(int number, String text, {bool? included}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$number. ',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade700,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: included == true ? FontWeight.w600 : FontWeight.w400,
              color: included == true
                  ? AppColors.primary
                  : AppColors.textBlack87,
            ),
          ),
        ),
      ],
    );
  }
}
