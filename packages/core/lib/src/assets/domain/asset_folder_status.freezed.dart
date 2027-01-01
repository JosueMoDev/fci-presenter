// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'asset_folder_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AssetFolderStatus {

 String get path; int? get imageCount; int get fileCount;
/// Create a copy of AssetFolderStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssetFolderStatusCopyWith<AssetFolderStatus> get copyWith => _$AssetFolderStatusCopyWithImpl<AssetFolderStatus>(this as AssetFolderStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AssetFolderStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssetFolderStatus&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.imageCount, _this.imageCount) || other.imageCount == _this.imageCount)&&(identical(other.fileCount, _this.fileCount) || other.fileCount == _this.fileCount));
}


@override
int get hashCode {
  final _this = this as AssetFolderStatus;
  return Object.hash(runtimeType,_this.path,_this.imageCount,_this.fileCount);
}

@override
String toString() {
  final _this = this as AssetFolderStatus;
  return 'AssetFolderStatus(path: ${_this.path}, imageCount: ${_this.imageCount}, fileCount: ${_this.fileCount})';
}


}

/// @nodoc
abstract mixin class $AssetFolderStatusCopyWith<$Res>  {
  factory $AssetFolderStatusCopyWith(AssetFolderStatus value, $Res Function(AssetFolderStatus) _then) = _$AssetFolderStatusCopyWithImpl;
@useResult
$Res call({
 String path, int? imageCount, int fileCount
});




}
/// @nodoc
class _$AssetFolderStatusCopyWithImpl<$Res>
    implements $AssetFolderStatusCopyWith<$Res> {
  _$AssetFolderStatusCopyWithImpl(this._self, this._then);

  final AssetFolderStatus _self;
  final $Res Function(AssetFolderStatus) _then;

/// Create a copy of AssetFolderStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? imageCount = freezed,Object? fileCount = null,}) {
  return _then(AssetFolderStatus(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,fileCount: null == fileCount ? _self.fileCount : fileCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AssetFolderStatus].
extension AssetFolderStatusPatterns on AssetFolderStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssetFolderStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssetFolderStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssetFolderStatus value)  $default,){
final _that = this;
switch (_that) {
case _AssetFolderStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssetFolderStatus value)?  $default,){
final _that = this;
switch (_that) {
case _AssetFolderStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  int? imageCount,  int fileCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssetFolderStatus() when $default != null:
return $default(_that.path,_that.imageCount,_that.fileCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  int? imageCount,  int fileCount)  $default,) {final _that = this;
switch (_that) {
case _AssetFolderStatus():
return $default(_that.path,_that.imageCount,_that.fileCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  int? imageCount,  int fileCount)?  $default,) {final _that = this;
switch (_that) {
case _AssetFolderStatus() when $default != null:
return $default(_that.path,_that.imageCount,_that.fileCount);case _:
  return null;

}
}

}

/// @nodoc


class _AssetFolderStatus extends AssetFolderStatus {
  const _AssetFolderStatus({required this.path, this.imageCount, this.fileCount = 0}): super._();
  

@override final  String path;
@override final  int? imageCount;
@override@JsonKey() final  int fileCount;

/// Create a copy of AssetFolderStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssetFolderStatusCopyWith<_AssetFolderStatus> get copyWith => __$AssetFolderStatusCopyWithImpl<_AssetFolderStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssetFolderStatus&&(identical(other.path, path) || other.path == path)&&(identical(other.imageCount, imageCount) || other.imageCount == imageCount)&&(identical(other.fileCount, fileCount) || other.fileCount == fileCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,imageCount,fileCount);
}

@override
String toString() {
    return 'AssetFolderStatus(path: $path, imageCount: $imageCount, fileCount: $fileCount)';
}


}

/// @nodoc
abstract mixin class _$AssetFolderStatusCopyWith<$Res> implements $AssetFolderStatusCopyWith<$Res> {
  factory _$AssetFolderStatusCopyWith(_AssetFolderStatus value, $Res Function(_AssetFolderStatus) _then) = __$AssetFolderStatusCopyWithImpl;
@override @useResult
$Res call({
 String path, int? imageCount, int fileCount
});




}
/// @nodoc
class __$AssetFolderStatusCopyWithImpl<$Res>
    implements _$AssetFolderStatusCopyWith<$Res> {
  __$AssetFolderStatusCopyWithImpl(this._self, this._then);

  final _AssetFolderStatus _self;
  final $Res Function(_AssetFolderStatus) _then;

/// Create a copy of AssetFolderStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? imageCount = freezed,Object? fileCount = null,}) {
  return _then(_AssetFolderStatus(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,imageCount: freezed == imageCount ? _self.imageCount : imageCount // ignore: cast_nullable_to_non_nullable
as int?,fileCount: null == fileCount ? _self.fileCount : fileCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
