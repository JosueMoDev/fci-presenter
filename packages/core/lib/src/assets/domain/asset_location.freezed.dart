// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'asset_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AssetLocation {

 String get path; String? get permission;
/// Create a copy of AssetLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssetLocationCopyWith<AssetLocation> get copyWith => _$AssetLocationCopyWithImpl<AssetLocation>(this as AssetLocation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AssetLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssetLocation&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.permission, _this.permission) || other.permission == _this.permission));
}


@override
int get hashCode {
  final _this = this as AssetLocation;
  return Object.hash(runtimeType,_this.path,_this.permission);
}

@override
String toString() {
  final _this = this as AssetLocation;
  return 'AssetLocation(path: ${_this.path}, permission: ${_this.permission})';
}


}

/// @nodoc
abstract mixin class $AssetLocationCopyWith<$Res>  {
  factory $AssetLocationCopyWith(AssetLocation value, $Res Function(AssetLocation) _then) = _$AssetLocationCopyWithImpl;
@useResult
$Res call({
 String path, String? permission
});




}
/// @nodoc
class _$AssetLocationCopyWithImpl<$Res>
    implements $AssetLocationCopyWith<$Res> {
  _$AssetLocationCopyWithImpl(this._self, this._then);

  final AssetLocation _self;
  final $Res Function(AssetLocation) _then;

/// Create a copy of AssetLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? permission = freezed,}) {
  return _then(AssetLocation(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,permission: freezed == permission ? _self.permission : permission // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AssetLocation].
extension AssetLocationPatterns on AssetLocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssetLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssetLocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssetLocation value)  $default,){
final _that = this;
switch (_that) {
case _AssetLocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssetLocation value)?  $default,){
final _that = this;
switch (_that) {
case _AssetLocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String? permission)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssetLocation() when $default != null:
return $default(_that.path,_that.permission);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String? permission)  $default,) {final _that = this;
switch (_that) {
case _AssetLocation():
return $default(_that.path,_that.permission);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String? permission)?  $default,) {final _that = this;
switch (_that) {
case _AssetLocation() when $default != null:
return $default(_that.path,_that.permission);case _:
  return null;

}
}

}

/// @nodoc


class _AssetLocation extends AssetLocation {
  const _AssetLocation({required this.path, this.permission}): super._();
  

@override final  String path;
@override final  String? permission;

/// Create a copy of AssetLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssetLocationCopyWith<_AssetLocation> get copyWith => __$AssetLocationCopyWithImpl<_AssetLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssetLocation&&(identical(other.path, path) || other.path == path)&&(identical(other.permission, permission) || other.permission == permission));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,permission);
}

@override
String toString() {
    return 'AssetLocation(path: $path, permission: $permission)';
}


}

/// @nodoc
abstract mixin class _$AssetLocationCopyWith<$Res> implements $AssetLocationCopyWith<$Res> {
  factory _$AssetLocationCopyWith(_AssetLocation value, $Res Function(_AssetLocation) _then) = __$AssetLocationCopyWithImpl;
@override @useResult
$Res call({
 String path, String? permission
});




}
/// @nodoc
class __$AssetLocationCopyWithImpl<$Res>
    implements _$AssetLocationCopyWith<$Res> {
  __$AssetLocationCopyWithImpl(this._self, this._then);

  final _AssetLocation _self;
  final $Res Function(_AssetLocation) _then;

/// Create a copy of AssetLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? permission = freezed,}) {
  return _then(_AssetLocation(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,permission: freezed == permission ? _self.permission : permission // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
