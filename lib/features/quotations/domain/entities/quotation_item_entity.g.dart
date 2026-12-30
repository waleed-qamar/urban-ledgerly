// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_item_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuotationItemEntity _$QuotationItemEntityFromJson(Map<String, dynamic> json) =>
    _QuotationItemEntity(
      id: (json['id'] as num?)?.toInt(),
      productId: (json['productId'] as num?)?.toInt(),
      setId: (json['setId'] as num?)?.toInt(),
      isSet: json['isSet'] as bool? ?? false,
      price: (json['price'] as num).toDouble(),
    );

Map<String, dynamic> _$QuotationItemEntityToJson(
  _QuotationItemEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'productId': instance.productId,
  'setId': instance.setId,
  'isSet': instance.isSet,
  'price': instance.price,
};
