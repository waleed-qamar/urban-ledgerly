import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:ledgerly/features/client/domain/entities/client_entity.dart';
import 'package:ledgerly/features/orders/domain/entities/supplier_entity.dart';
import 'package:ledgerly/features/products/domain/entities/product_entity.dart';
import 'package:ledgerly/features/products/domain/entities/product_set_entity.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class QuotationPdfGenerator {
  static const Map<String, _LetterheadMargins> _letterheadMargins = {
    'encore_enterprises': _LetterheadMargins(
      top: 130,
      bottom: 170,
      sides: 36,
    ),
    'urban_constructions': _LetterheadMargins(
      top: 190,
      bottom: 170,
      sides: 36,
    ),
    'urban_composites': _LetterheadMargins(
      top: 130,
      bottom: 170,
      sides: 36,
    ),
  };

  static const _LetterheadMargins _defaultMargins = _LetterheadMargins(
    top: 130,
    bottom: 170,
    sides: 36,
  );

  static String detectSupplierStyle(String supplierName) {
    final lower = supplierName.toLowerCase();
    if (lower.contains('composites')) return 'urban_composites';
    if (lower.contains('constructions')) return 'urban_constructions';
    if (lower.contains('encore')) return 'encore_enterprises';
    return 'encore_enterprises';
  }

  static String _formatPrice(double value) {
    if (value == value.roundToDouble()) {
      return NumberFormat.decimalPattern('en_IN').format(value.toInt());
    }
    return NumberFormat('#,##,##0.00', 'en_IN').format(value);
  }

  static Future<Uint8List> buildQuotationPdf({
    required QuotationEntity quotation,
    required Map<int, ProductEntity> products,
    Map<int, ProductSetEntity> sets = const {},
    ClientEntity? client,
    SupplierEntity? supplier,
  }) async {
    final doc = pw.Document();
    final assetName = detectSupplierStyle(supplier?.name ?? '');

    pw.MemoryImage? backgroundLetterhead;
    try {
      final imageData = await rootBundle.load('assets/$assetName.png');
      backgroundLetterhead = pw.MemoryImage(imageData.buffer.asUint8List());
    } catch (e) {
      debugPrint(
        'Warning: Background template image assets/$assetName.png not found: $e',
      );
    }

    final margins = _letterheadMargins[assetName] ?? _defaultMargins;
    final dateStr = DateFormat('dd-MM-yyyy').format(quotation.quotationDate);
    final quoteNumber = 'QT-${quotation.id ?? ''}';

    final clientName = client?.clientName ?? 'Client #${quotation.clientId}';
    final clientDept = client?.department ?? '';
    final clientAddr = client?.clientAddress ?? '';
    final clientContact = client?.contactNumber ?? '';

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.only(
            top: margins.top,
            bottom: margins.bottom,
            left: margins.sides,
            right: margins.sides,
          ),
          buildBackground: (context) => backgroundLetterhead != null
              ? pw.FullPage(
                  ignoreMargins: true,
                  child: pw.Image(backgroundLetterhead, fit: pw.BoxFit.fill),
                )
              : pw.SizedBox(),
        ),
        build: (context) {
          final widgets = <pw.Widget>[
            // Title
            pw.Center(
              child: pw.Text(
                'QUOTATION',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.5,
                  color: PdfColors.teal900,
                ),
              ),
            ),
            pw.SizedBox(height: 14),

            // Meta Row: Client Info & Quotation Info
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400, width: 0.7),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'TO:',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          clientName,
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if (clientDept.trim().isNotEmpty)
                          pw.Text(
                            'Department: $clientDept',
                            style: const pw.TextStyle(fontSize: 9.5),
                          ),
                        if (clientAddr.trim().isNotEmpty)
                          pw.Text(
                            clientAddr,
                            style: const pw.TextStyle(fontSize: 9.5),
                          ),
                        if (clientContact.trim().isNotEmpty)
                          pw.Text(
                            'Contact: $clientContact',
                            style: const pw.TextStyle(fontSize: 9.5),
                          ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 16),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Quotation #: $quoteNumber',
                          style: pw.TextStyle(
                            fontSize: 10.5,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Date: $dateStr',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                        if (supplier != null) ...[
                          pw.SizedBox(height: 4),
                          pw.Text(
                            supplier.name,
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.grey800,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // Product & Rate Table (No Quantity)
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF006D5B),
              ),
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
              ),
              cellStyle: const pw.TextStyle(fontSize: 10),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              columnWidths: {
                0: const pw.FixedColumnWidth(46),
                1: const pw.FlexColumnWidth(4),
                2: const pw.FlexColumnWidth(1.6),
              },
              cellAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerRight,
              },
              headerAlignments: {
                0: pw.Alignment.center,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.centerRight,
              },
              headers: const ['S.No', 'Product Description', 'Rate / Price (PKR)'],
              data: List.generate(quotation.items.length, (index) {
                final item = quotation.items[index];
                final String name;
                final String? desc;
                if (item.isSet) {
                  final productSet = sets[item.setId];
                  name = '${productSet?.name ?? 'Set #${item.setId ?? ''}'} (Set)';
                  desc = productSet?.description?.trim();
                } else {
                  final product = products[item.productId];
                  name = product?.name ?? 'Product #${item.productId ?? ''}';
                  desc = product?.description?.trim();
                }
                final label = (desc != null && desc.isNotEmpty)
                    ? '$name\n$desc'
                    : name;

                return [
                  '${index + 1}',
                  label,
                  _formatPrice(item.price),
                ];
              }),
            ),
          ];

          final termLines = <String>[
            quotation.whtIncluded
                ? 'Withholding Tax (WHT) is included in the quoted prices.'
                : 'Withholding Tax (WHT) is not included in the quoted prices.',
            quotation.gstIncluded
                ? 'General Sales Tax (GST) is included in the quoted prices.'
                : 'General Sales Tax (GST) is not included in the quoted prices.',
            quotation.transportationIncluded
                ? 'Transportation charges are included in the quoted prices.'
                : 'Transportation charges are not included in the quoted prices.',
          ];

          if (quotation.notes != null && quotation.notes!.trim().isNotEmpty) {
            final extraLines = quotation.notes!
                .split('\n')
                .map((line) => line.trim())
                .where((line) => line.isNotEmpty);
            termLines.addAll(extraLines);
          }

          widgets.addAll([
            pw.SizedBox(height: 18),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Terms & Conditions:',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey900,
                  ),
                ),
                pw.SizedBox(height: 6),
                ...List.generate(
                  termLines.length,
                  (i) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 4),
                    child: pw.Text(
                      '${i + 1}. ${termLines[i]}',
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.grey900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ]);

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  static Future<void> printQuotation({
    required QuotationEntity quotation,
    required Map<int, ProductEntity> products,
    Map<int, ProductSetEntity> sets = const {},
    ClientEntity? client,
    SupplierEntity? supplier,
  }) async {
    final bytes = await buildQuotationPdf(
      quotation: quotation,
      products: products,
      sets: sets,
      client: client,
      supplier: supplier,
    );
    await Printing.layoutPdf(
      name: _fileName(quotation, client),
      onLayout: (_) async => bytes,
    );
  }

  static Future<void> saveQuotationPdf({
    required QuotationEntity quotation,
    required Map<int, ProductEntity> products,
    Map<int, ProductSetEntity> sets = const {},
    ClientEntity? client,
    SupplierEntity? supplier,
  }) async {
    final bytes = await buildQuotationPdf(
      quotation: quotation,
      products: products,
      sets: sets,
      client: client,
      supplier: supplier,
    );
    await FileSaver.instance.saveFile(
      name: _fileName(quotation, client),
      bytes: bytes,
      fileExtension: 'pdf',
      mimeType: MimeType.pdf,
    );
  }

  static String _fileName(QuotationEntity quotation, ClientEntity? client) {
    final safeClient = (client?.clientName ?? 'Client')
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\- ]'), '')
        .trim()
        .replaceAll(' ', '_');
    return 'Quotation_${quotation.id ?? 'new'}_$safeClient';
  }
}

class _LetterheadMargins {
  final double top;
  final double bottom;
  final double sides;

  const _LetterheadMargins({
    required this.top,
    required this.bottom,
    required this.sides,
  });
}
