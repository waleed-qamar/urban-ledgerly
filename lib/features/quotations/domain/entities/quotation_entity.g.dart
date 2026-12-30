// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quotation_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuotationEntity _$QuotationEntityFromJson(Map<String, dynamic> json) =>
    _QuotationEntity(
      id: (json['id'] as num?)?.toInt(),
      clientId: (json['clientId'] as num).toInt(),
      supplierId: (json['supplierId'] as num?)?.toInt(),
      quotationDate: DateTime.parse(json['quotationDate'] as String),
      whtIncluded: json['whtIncluded'] as bool? ?? false,
      gstIncluded: json['gstIncluded'] as bool? ?? false,
      transportationIncluded: json['transportationIncluded'] as bool? ?? false,
      notes: json['notes'] as String?,
      items: (json['items'] as List<dynamic>)
          .map((e) => QuotationItemEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$QuotationEntityToJson(_QuotationEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clientId': instance.clientId,
      'supplierId': instance.supplierId,
      'quotationDate': instance.quotationDate.toIso8601String(),
      'whtIncluded': instance.whtIncluded,
      'gstIncluded': instance.gstIncluded,
      'transportationIncluded': instance.transportationIncluded,
      'notes': instance.notes,
      'items': instance.items,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
