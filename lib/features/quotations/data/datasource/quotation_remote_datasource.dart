import 'package:ledgerly/core/utils/supabase_handler.dart';
import 'package:ledgerly/features/quotations/domain/entities/quotation_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuotationRemoteDatasource {
  final SupabaseClient _client;

  static const String _quotationSelect =
      'id, clientId:client_id, supplierId:supplier_id, '
      'quotationDate:quotation_date, '
      'whtIncluded:wht_included, gstIncluded:gst_included, '
      'transportationIncluded:transportation_included, notes, '
      'createdAt:created_at, updatedAt:updated_at, '
      'items:quotation_items(id, productId:product_id, setId:set_id, isSet:is_set, price)';

  QuotationRemoteDatasource(this._client);

  Future<List<QuotationEntity>> getQuotations() async {
    return supabaseSafeCall(() async {
      final response = await _client
          .from('quotations')
          .select(_quotationSelect)
          .order('quotation_date', ascending: false)
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => QuotationEntity.fromJson(_normalizeRow(e)))
          .toList();
    });
  }

  Future<List<QuotationEntity>> getQuotationsByClient(int clientId) async {
    return supabaseSafeCall(() async {
      final response = await _client
          .from('quotations')
          .select(_quotationSelect)
          .eq('client_id', clientId)
          .order('quotation_date', ascending: false)
          .order('created_at', ascending: false);

      return (response as List)
          .map((e) => QuotationEntity.fromJson(_normalizeRow(e)))
          .toList();
    });
  }

  Future<QuotationEntity> getQuotationById(int id) async {
    return supabaseSafeCall(() async {
      final response = await _client
          .from('quotations')
          .select(_quotationSelect)
          .eq('id', id)
          .single();

      return QuotationEntity.fromJson(_normalizeRow(response));
    });
  }

  Future<QuotationEntity> createQuotation(QuotationEntity quotation) async {
    return supabaseSafeCall(() async {
      final dateOnly = _formatIsoDate(quotation.quotationDate);
      final userId = _client.auth.currentUser?.id;

      final inserted = await _client
          .from('quotations')
          .insert({
            'client_id': quotation.clientId,
            'supplier_id': quotation.supplierId,
            'quotation_date': dateOnly,
            'wht_included': quotation.whtIncluded,
            'gst_included': quotation.gstIncluded,
            'transportation_included': quotation.transportationIncluded,
            'notes': _cleanNotes(quotation.notes),
            'created_by': userId,
          })
          .select('id')
          .single();

      final quotationId = inserted['id'] as int;

      if (quotation.items.isNotEmpty) {
        final itemRows = quotation.items
            .map(
              (item) => {
                'quotation_id': quotationId,
                'product_id': item.isSet ? null : item.productId,
                'set_id': item.isSet ? item.setId : null,
                'is_set': item.isSet,
                'price': item.price,
              },
            )
            .toList();

        await _client.from('quotation_items').insert(itemRows);
      }

      return getQuotationById(quotationId);
    });
  }

  Future<void> updateQuotation(QuotationEntity quotation) async {
    await supabaseSafeCall(() async {
      final quotationId = quotation.id;
      if (quotationId == null) {
        throw Exception('Quotation ID is required for update.');
      }

      final existing = await getQuotationById(quotationId);

      await _client
          .from('quotations')
          .update({
            'client_id': quotation.clientId,
            'supplier_id': quotation.supplierId,
            'quotation_date': _formatIsoDate(quotation.quotationDate),
            'wht_included': quotation.whtIncluded,
            'gst_included': quotation.gstIncluded,
            'transportation_included': quotation.transportationIncluded,
            'notes': _cleanNotes(quotation.notes),
          })
          .eq('id', quotationId);

      // Granular sync of quotation_items (preserves audit trail cleanly)
      final keptIds = quotation.items
          .map((e) => e.id)
          .whereType<int>()
          .toSet();

      final toDelete = existing.items
          .where((e) => e.id != null && !keptIds.contains(e.id))
          .toList();

      for (final item in toDelete) {
        await _client.from('quotation_items').delete().eq('id', item.id!);
      }

      for (final item in quotation.items) {
        if (item.id != null) {
          await _client
              .from('quotation_items')
              .update({
                'product_id': item.isSet ? null : item.productId,
                'set_id': item.isSet ? item.setId : null,
                'is_set': item.isSet,
                'price': item.price,
              })
              .eq('id', item.id!);
        } else {
          await _client.from('quotation_items').insert({
            'quotation_id': quotationId,
            'product_id': item.isSet ? null : item.productId,
            'set_id': item.isSet ? item.setId : null,
            'is_set': item.isSet,
            'price': item.price,
          });
        }
      }
    });
  }

  Future<void> deleteQuotation(int id) async {
    await supabaseSafeCall(() async {
      await _client.from('quotations').delete().eq('id', id);
    });
  }

  Map<String, dynamic> _normalizeRow(Map<String, dynamic> row) {
    final normalized = Map<String, dynamic>.from(row);
    normalized['quotationDate'] =
        (normalized['quotationDate'] ??
                normalized['quotation_date'] ??
                normalized['createdAt'] ??
                normalized['created_at'] ??
                DateTime.now().toIso8601String())
            .toString();
    normalized['notes'] = normalized['notes']?.toString();
    normalized['whtIncluded'] =
        normalized['whtIncluded'] ?? normalized['wht_included'] ?? false;
    normalized['gstIncluded'] =
        normalized['gstIncluded'] ?? normalized['gst_included'] ?? false;
    normalized['transportationIncluded'] =
        normalized['transportationIncluded'] ??
        normalized['transportation_included'] ??
        false;

    final rawItems = normalized['items'];
    if (rawItems is List) {
      normalized['items'] = rawItems.map((item) {
        final m = Map<String, dynamic>.from(item as Map);
        final rawPrice = m['price'];
        if (rawPrice is int) {
          m['price'] = rawPrice.toDouble();
        } else if (rawPrice is String) {
          m['price'] = double.tryParse(rawPrice) ?? 0.0;
        }
        m['isSet'] = m['isSet'] ?? m['is_set'] ?? false;
        return m;
      }).toList();
    } else {
      normalized['items'] = <Map<String, dynamic>>[];
    }

    return normalized;
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? _cleanNotes(String? notes) {
    final trimmed = notes?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
