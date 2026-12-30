// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quotation_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QuotationEntity {

 int? get id; int get clientId; int? get supplierId; DateTime get quotationDate; bool get whtIncluded; bool get gstIncluded; bool get transportationIncluded; String? get notes; List<QuotationItemEntity> get items; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of QuotationEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuotationEntityCopyWith<QuotationEntity> get copyWith => _$QuotationEntityCopyWithImpl<QuotationEntity>(this as QuotationEntity, _$identity);

  /// Serializes this QuotationEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuotationEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.quotationDate, quotationDate) || other.quotationDate == quotationDate)&&(identical(other.whtIncluded, whtIncluded) || other.whtIncluded == whtIncluded)&&(identical(other.gstIncluded, gstIncluded) || other.gstIncluded == gstIncluded)&&(identical(other.transportationIncluded, transportationIncluded) || other.transportationIncluded == transportationIncluded)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,clientId,supplierId,quotationDate,whtIncluded,gstIncluded,transportationIncluded,notes,const DeepCollectionEquality().hash(items),createdAt,updatedAt);

@override
String toString() {
  return 'QuotationEntity(id: $id, clientId: $clientId, supplierId: $supplierId, quotationDate: $quotationDate, whtIncluded: $whtIncluded, gstIncluded: $gstIncluded, transportationIncluded: $transportationIncluded, notes: $notes, items: $items, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $QuotationEntityCopyWith<$Res>  {
  factory $QuotationEntityCopyWith(QuotationEntity value, $Res Function(QuotationEntity) _then) = _$QuotationEntityCopyWithImpl;
@useResult
$Res call({
 int? id, int clientId, int? supplierId, DateTime quotationDate, bool whtIncluded, bool gstIncluded, bool transportationIncluded, String? notes, List<QuotationItemEntity> items, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$QuotationEntityCopyWithImpl<$Res>
    implements $QuotationEntityCopyWith<$Res> {
  _$QuotationEntityCopyWithImpl(this._self, this._then);

  final QuotationEntity _self;
  final $Res Function(QuotationEntity) _then;

/// Create a copy of QuotationEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? clientId = null,Object? supplierId = freezed,Object? quotationDate = null,Object? whtIncluded = null,Object? gstIncluded = null,Object? transportationIncluded = null,Object? notes = freezed,Object? items = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as int,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,quotationDate: null == quotationDate ? _self.quotationDate : quotationDate // ignore: cast_nullable_to_non_nullable
as DateTime,whtIncluded: null == whtIncluded ? _self.whtIncluded : whtIncluded // ignore: cast_nullable_to_non_nullable
as bool,gstIncluded: null == gstIncluded ? _self.gstIncluded : gstIncluded // ignore: cast_nullable_to_non_nullable
as bool,transportationIncluded: null == transportationIncluded ? _self.transportationIncluded : transportationIncluded // ignore: cast_nullable_to_non_nullable
as bool,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<QuotationItemEntity>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [QuotationEntity].
extension QuotationEntityPatterns on QuotationEntity {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuotationEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuotationEntity() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuotationEntity value)  $default,){
final _that = this;
switch (_that) {
case _QuotationEntity():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuotationEntity value)?  $default,){
final _that = this;
switch (_that) {
case _QuotationEntity() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  int clientId,  int? supplierId,  DateTime quotationDate,  bool whtIncluded,  bool gstIncluded,  bool transportationIncluded,  String? notes,  List<QuotationItemEntity> items,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuotationEntity() when $default != null:
return $default(_that.id,_that.clientId,_that.supplierId,_that.quotationDate,_that.whtIncluded,_that.gstIncluded,_that.transportationIncluded,_that.notes,_that.items,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  int clientId,  int? supplierId,  DateTime quotationDate,  bool whtIncluded,  bool gstIncluded,  bool transportationIncluded,  String? notes,  List<QuotationItemEntity> items,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _QuotationEntity():
return $default(_that.id,_that.clientId,_that.supplierId,_that.quotationDate,_that.whtIncluded,_that.gstIncluded,_that.transportationIncluded,_that.notes,_that.items,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  int clientId,  int? supplierId,  DateTime quotationDate,  bool whtIncluded,  bool gstIncluded,  bool transportationIncluded,  String? notes,  List<QuotationItemEntity> items,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _QuotationEntity() when $default != null:
return $default(_that.id,_that.clientId,_that.supplierId,_that.quotationDate,_that.whtIncluded,_that.gstIncluded,_that.transportationIncluded,_that.notes,_that.items,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuotationEntity implements QuotationEntity {
  const _QuotationEntity({this.id, required this.clientId, this.supplierId, required this.quotationDate, this.whtIncluded = false, this.gstIncluded = false, this.transportationIncluded = false, this.notes, required final  List<QuotationItemEntity> items, this.createdAt, this.updatedAt}): _items = items;
  factory _QuotationEntity.fromJson(Map<String, dynamic> json) => _$QuotationEntityFromJson(json);

@override final  int? id;
@override final  int clientId;
@override final  int? supplierId;
@override final  DateTime quotationDate;
@override@JsonKey() final  bool whtIncluded;
@override@JsonKey() final  bool gstIncluded;
@override@JsonKey() final  bool transportationIncluded;
@override final  String? notes;
 final  List<QuotationItemEntity> _items;
@override List<QuotationItemEntity> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of QuotationEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuotationEntityCopyWith<_QuotationEntity> get copyWith => __$QuotationEntityCopyWithImpl<_QuotationEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuotationEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuotationEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.quotationDate, quotationDate) || other.quotationDate == quotationDate)&&(identical(other.whtIncluded, whtIncluded) || other.whtIncluded == whtIncluded)&&(identical(other.gstIncluded, gstIncluded) || other.gstIncluded == gstIncluded)&&(identical(other.transportationIncluded, transportationIncluded) || other.transportationIncluded == transportationIncluded)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,clientId,supplierId,quotationDate,whtIncluded,gstIncluded,transportationIncluded,notes,const DeepCollectionEquality().hash(_items),createdAt,updatedAt);

@override
String toString() {
  return 'QuotationEntity(id: $id, clientId: $clientId, supplierId: $supplierId, quotationDate: $quotationDate, whtIncluded: $whtIncluded, gstIncluded: $gstIncluded, transportationIncluded: $transportationIncluded, notes: $notes, items: $items, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$QuotationEntityCopyWith<$Res> implements $QuotationEntityCopyWith<$Res> {
  factory _$QuotationEntityCopyWith(_QuotationEntity value, $Res Function(_QuotationEntity) _then) = __$QuotationEntityCopyWithImpl;
@override @useResult
$Res call({
 int? id, int clientId, int? supplierId, DateTime quotationDate, bool whtIncluded, bool gstIncluded, bool transportationIncluded, String? notes, List<QuotationItemEntity> items, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$QuotationEntityCopyWithImpl<$Res>
    implements _$QuotationEntityCopyWith<$Res> {
  __$QuotationEntityCopyWithImpl(this._self, this._then);

  final _QuotationEntity _self;
  final $Res Function(_QuotationEntity) _then;

/// Create a copy of QuotationEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? clientId = null,Object? supplierId = freezed,Object? quotationDate = null,Object? whtIncluded = null,Object? gstIncluded = null,Object? transportationIncluded = null,Object? notes = freezed,Object? items = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_QuotationEntity(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as int,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as int?,quotationDate: null == quotationDate ? _self.quotationDate : quotationDate // ignore: cast_nullable_to_non_nullable
as DateTime,whtIncluded: null == whtIncluded ? _self.whtIncluded : whtIncluded // ignore: cast_nullable_to_non_nullable
as bool,gstIncluded: null == gstIncluded ? _self.gstIncluded : gstIncluded // ignore: cast_nullable_to_non_nullable
as bool,transportationIncluded: null == transportationIncluded ? _self.transportationIncluded : transportationIncluded // ignore: cast_nullable_to_non_nullable
as bool,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<QuotationItemEntity>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
