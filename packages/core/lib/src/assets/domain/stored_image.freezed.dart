// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stored_image.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StoredImage {

 String get name; String get path;
/// Create a copy of StoredImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoredImageCopyWith<StoredImage> get copyWith => _$StoredImageCopyWithImpl<StoredImage>(this as StoredImage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StoredImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoredImage&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.path, _this.path) || other.path == _this.path));
}


@override
int get hashCode {
  final _this = this as StoredImage;
  return Object.hash(runtimeType,_this.name,_this.path);
}

@override
String toString() {
  final _this = this as StoredImage;
  return 'StoredImage(name: ${_this.name}, path: ${_this.path})';
}


}

/// @nodoc
abstract mixin class $StoredImageCopyWith<$Res>  {
  factory $StoredImageCopyWith(StoredImage value, $Res Function(StoredImage) _then) = _$StoredImageCopyWithImpl;
@useResult
$Res call({
 String name, String path
});




}
/// @nodoc
class _$StoredImageCopyWithImpl<$Res>
    implements $StoredImageCopyWith<$Res> {
  _$StoredImageCopyWithImpl(this._self, this._then);

  final StoredImage _self;
  final $Res Function(StoredImage) _then;

/// Create a copy of StoredImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? path = null,}) {
  return _then(StoredImage(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StoredImage].
extension StoredImagePatterns on StoredImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoredImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoredImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoredImage value)  $default,){
final _that = this;
switch (_that) {
case _StoredImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoredImage value)?  $default,){
final _that = this;
switch (_that) {
case _StoredImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String path)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoredImage() when $default != null:
return $default(_that.name,_that.path);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String path)  $default,) {final _that = this;
switch (_that) {
case _StoredImage():
return $default(_that.name,_that.path);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String path)?  $default,) {final _that = this;
switch (_that) {
case _StoredImage() when $default != null:
return $default(_that.name,_that.path);case _:
  return null;

}
}

}

/// @nodoc


class _StoredImage implements StoredImage {
  const _StoredImage({required this.name, required this.path});
  

@override final  String name;
@override final  String path;

/// Create a copy of StoredImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoredImageCopyWith<_StoredImage> get copyWith => __$StoredImageCopyWithImpl<_StoredImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoredImage&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,path);
}

@override
String toString() {
    return 'StoredImage(name: $name, path: $path)';
}


}

/// @nodoc
abstract mixin class _$StoredImageCopyWith<$Res> implements $StoredImageCopyWith<$Res> {
  factory _$StoredImageCopyWith(_StoredImage value, $Res Function(_StoredImage) _then) = __$StoredImageCopyWithImpl;
@override @useResult
$Res call({
 String name, String path
});




}
/// @nodoc
class __$StoredImageCopyWithImpl<$Res>
    implements _$StoredImageCopyWith<$Res> {
  __$StoredImageCopyWithImpl(this._self, this._then);

  final _StoredImage _self;
  final $Res Function(_StoredImage) _then;

/// Create a copy of StoredImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? path = null,}) {
  return _then(_StoredImage(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
