import 'package:freezed_annotation/freezed_annotation.dart';

import 'quotation_item_entity.dart';

part 'quotation_entity.freezed.dart';
part 'quotation_entity.g.dart';

@freezed
abstract class QuotationEntity with _$QuotationEntity {
  const factory QuotationEntity({
    int? id,
    required int clientId,
    int? supplierId,
    required DateTime quotationDate,
    @Default(false) bool whtIncluded,
    @Default(false) bool gstIncluded,
    @Default(false) bool transportationIncluded,
    String? notes,
    required List<QuotationItemEntity> items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _QuotationEntity;

  factory QuotationEntity.fromJson(Map<String, dynamic> json) =>
      _$QuotationEntityFromJson(json);
}
