// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'asset_copy.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AssetCopy {

 String get from; String get to; Map<String, String> get newNames; List<String> get created; List<String> get createdFolders; List<String> get removableFolders; bool get hasSubfolders;
/// Create a copy of AssetCopy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssetCopyCopyWith<AssetCopy> get copyWith => _$AssetCopyCopyWithImpl<AssetCopy>(this as AssetCopy, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AssetCopy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssetCopy&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&const DeepCollectionEquality().equals(other.newNames, _this.newNames)&&const DeepCollectionEquality().equals(other.created, _this.created)&&const DeepCollectionEquality().equals(other.createdFolders, _this.createdFolders)&&const DeepCollectionEquality().equals(other.removableFolders, _this.removableFolders)&&(identical(other.hasSubfolders, _this.hasSubfolders) || other.hasSubfolders == _this.hasSubfolders));
}


@override
int get hashCode {
  final _this = this as AssetCopy;
  return Object.hash(runtimeType,_this.from,_this.to,const DeepCollectionEquality().hash(_this.newNames),const DeepCollectionEquality().hash(_this.created),const DeepCollectionEquality().hash(_this.createdFolders),const DeepCollectionEquality().hash(_this.removableFolders),_this.hasSubfolders);
}

@override
String toString() {
  final _this = this as AssetCopy;
  return 'AssetCopy(from: ${_this.from}, to: ${_this.to}, newNames: ${_this.newNames}, created: ${_this.created}, createdFolders: ${_this.createdFolders}, removableFolders: ${_this.removableFolders}, hasSubfolders: ${_this.hasSubfolders})';
}


}

/// @nodoc
abstract mixin class $AssetCopyCopyWith<$Res>  {
  factory $AssetCopyCopyWith(AssetCopy value, $Res Function(AssetCopy) _then) = _$AssetCopyCopyWithImpl;
@useResult
$Res call({
 String from, String to, Map<String, String> newNames, List<String> created, List<String> createdFolders, List<String> removableFolders, bool hasSubfolders
});




}
/// @nodoc
class _$AssetCopyCopyWithImpl<$Res>
    implements $AssetCopyCopyWith<$Res> {
  _$AssetCopyCopyWithImpl(this._self, this._then);

  final AssetCopy _self;
  final $Res Function(AssetCopy) _then;

/// Create a copy of AssetCopy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,Object? newNames = null,Object? created = null,Object? createdFolders = null,Object? removableFolders = null,Object? hasSubfolders = null,}) {
  return _then(AssetCopy(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,newNames: null == newNames ? _self.newNames : newNames // ignore: cast_nullable_to_non_nullable
as Map<String, String>,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as List<String>,createdFolders: null == createdFolders ? _self.createdFolders : createdFolders // ignore: cast_nullable_to_non_nullable
as List<String>,removableFolders: null == removableFolders ? _self.removableFolders : removableFolders // ignore: cast_nullable_to_non_nullable
as List<String>,hasSubfolders: null == hasSubfolders ? _self.hasSubfolders : hasSubfolders // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AssetCopy].
extension AssetCopyPatterns on AssetCopy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssetCopy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssetCopy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssetCopy value)  $default,){
final _that = this;
switch (_that) {
case _AssetCopy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssetCopy value)?  $default,){
final _that = this;
switch (_that) {
case _AssetCopy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String from,  String to,  Map<String, String> newNames,  List<String> created,  List<String> createdFolders,  List<String> removableFolders,  bool hasSubfolders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssetCopy() when $default != null:
return $default(_that.from,_that.to,_that.newNames,_that.created,_that.createdFolders,_that.removableFolders,_that.hasSubfolders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String from,  String to,  Map<String, String> newNames,  List<String> created,  List<String> createdFolders,  List<String> removableFolders,  bool hasSubfolders)  $default,) {final _that = this;
switch (_that) {
case _AssetCopy():
return $default(_that.from,_that.to,_that.newNames,_that.created,_that.createdFolders,_that.removableFolders,_that.hasSubfolders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String from,  String to,  Map<String, String> newNames,  List<String> created,  List<String> createdFolders,  List<String> removableFolders,  bool hasSubfolders)?  $default,) {final _that = this;
switch (_that) {
case _AssetCopy() when $default != null:
return $default(_that.from,_that.to,_that.newNames,_that.created,_that.createdFolders,_that.removableFolders,_that.hasSubfolders);case _:
  return null;

}
}

}

/// @nodoc


class _AssetCopy implements AssetCopy {
  const _AssetCopy({required this.from, required this.to, required  Map<String, String> newNames, required  List<String> created, required  List<String> createdFolders, required  List<String> removableFolders, required this.hasSubfolders}): _newNames = newNames,_created = created,_createdFolders = createdFolders,_removableFolders = removableFolders;
  

@override final  String from;
@override final  String to;
 final  Map<String, String> _newNames;
@override Map<String, String> get newNames {
  if (_newNames is EqualUnmodifiableMapView) return _newNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_newNames);
}

 final  List<String> _created;
@override List<String> get created {
  if (_created is EqualUnmodifiableListView) return _created;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_created);
}

 final  List<String> _createdFolders;
@override List<String> get createdFolders {
  if (_createdFolders is EqualUnmodifiableListView) return _createdFolders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_createdFolders);
}

 final  List<String> _removableFolders;
@override List<String> get removableFolders {
  if (_removableFolders is EqualUnmodifiableListView) return _removableFolders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_removableFolders);
}

@override final  bool hasSubfolders;

/// Create a copy of AssetCopy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssetCopyCopyWith<_AssetCopy> get copyWith => __$AssetCopyCopyWithImpl<_AssetCopy>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssetCopy&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&const DeepCollectionEquality().equals(other.newNames, _newNames)&&const DeepCollectionEquality().equals(other.created, _created)&&const DeepCollectionEquality().equals(other.createdFolders, _createdFolders)&&const DeepCollectionEquality().equals(other.removableFolders, _removableFolders)&&(identical(other.hasSubfolders, hasSubfolders) || other.hasSubfolders == hasSubfolders));
}


@override
int get hashCode {
    return Object.hash(runtimeType,from,to,const DeepCollectionEquality().hash(_newNames),const DeepCollectionEquality().hash(_created),const DeepCollectionEquality().hash(_createdFolders),const DeepCollectionEquality().hash(_removableFolders),hasSubfolders);
}

@override
String toString() {
    return 'AssetCopy(from: $from, to: $to, newNames: $newNames, created: $created, createdFolders: $createdFolders, removableFolders: $removableFolders, hasSubfolders: $hasSubfolders)';
}


}

/// @nodoc
abstract mixin class _$AssetCopyCopyWith<$Res> implements $AssetCopyCopyWith<$Res> {
  factory _$AssetCopyCopyWith(_AssetCopy value, $Res Function(_AssetCopy) _then) = __$AssetCopyCopyWithImpl;
@override @useResult
$Res call({
 String from, String to, Map<String, String> newNames, List<String> created, List<String> createdFolders, List<String> removableFolders, bool hasSubfolders
});




}
/// @nodoc
class __$AssetCopyCopyWithImpl<$Res>
    implements _$AssetCopyCopyWith<$Res> {
  __$AssetCopyCopyWithImpl(this._self, this._then);

  final _AssetCopy _self;
  final $Res Function(_AssetCopy) _then;

/// Create a copy of AssetCopy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,Object? newNames = null,Object? created = null,Object? createdFolders = null,Object? removableFolders = null,Object? hasSubfolders = null,}) {
  return _then(_AssetCopy(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,newNames: null == newNames ? _self._newNames : newNames // ignore: cast_nullable_to_non_nullable
as Map<String, String>,created: null == created ? _self._created : created // ignore: cast_nullable_to_non_nullable
as List<String>,createdFolders: null == createdFolders ? _self._createdFolders : createdFolders // ignore: cast_nullable_to_non_nullable
as List<String>,removableFolders: null == removableFolders ? _self._removableFolders : removableFolders // ignore: cast_nullable_to_non_nullable
as List<String>,hasSubfolders: null == hasSubfolders ? _self.hasSubfolders : hasSubfolders // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
