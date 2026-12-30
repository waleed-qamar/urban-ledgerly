import 'package:freezed_annotation/freezed_annotation.dart';

part 'quotation_item_entity.freezed.dart';
part 'quotation_item_entity.g.dart';

@freezed
abstract class QuotationItemEntity with _$QuotationItemEntity {
  const factory QuotationItemEntity({
    int? id,
    int? productId,
    int? setId,
    @Default(false) bool isSet,
    required double price,
  }) = _QuotationItemEntity;

  factory QuotationItemEntity.fromJson(Map<String, dynamic> json) =>
      _$QuotationItemEntityFromJson(json);
}
