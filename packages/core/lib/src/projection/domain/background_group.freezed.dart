// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'background_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BackgroundGroup {

 List<String> get images; BackgroundPace get pace;
/// Create a copy of BackgroundGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackgroundGroupCopyWith<BackgroundGroup> get copyWith => _$BackgroundGroupCopyWithImpl<BackgroundGroup>(this as BackgroundGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BackgroundGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackgroundGroup&&const DeepCollectionEquality().equals(other.images, _this.images)&&(identical(other.pace, _this.pace) || other.pace == _this.pace));
}


@override
int get hashCode {
  final _this = this as BackgroundGroup;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.images),_this.pace);
}

@override
String toString() {
  final _this = this as BackgroundGroup;
  return 'BackgroundGroup(images: ${_this.images}, pace: ${_this.pace})';
}


}

/// @nodoc
abstract mixin class $BackgroundGroupCopyWith<$Res>  {
  factory $BackgroundGroupCopyWith(BackgroundGroup value, $Res Function(BackgroundGroup) _then) = _$BackgroundGroupCopyWithImpl;
@useResult
$Res call({
 List<String> images, BackgroundPace pace
});




}
/// @nodoc
class _$BackgroundGroupCopyWithImpl<$Res>
    implements $BackgroundGroupCopyWith<$Res> {
  _$BackgroundGroupCopyWithImpl(this._self, this._then);

  final BackgroundGroup _self;
  final $Res Function(BackgroundGroup) _then;

/// Create a copy of BackgroundGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? images = null,Object? pace = null,}) {
  return _then(BackgroundGroup(
images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<String>,pace: null == pace ? _self.pace : pace // ignore: cast_nullable_to_non_nullable
as BackgroundPace,
  ));
}

}


/// Adds pattern-matching-related methods to [BackgroundGroup].
extension BackgroundGroupPatterns on BackgroundGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackgroundGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackgroundGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackgroundGroup value)  $default,){
final _that = this;
switch (_that) {
case _BackgroundGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackgroundGroup value)?  $default,){
final _that = this;
switch (_that) {
case _BackgroundGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> images,  BackgroundPace pace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackgroundGroup() when $default != null:
return $default(_that.images,_that.pace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> images,  BackgroundPace pace)  $default,) {final _that = this;
switch (_that) {
case _BackgroundGroup():
return $default(_that.images,_that.pace);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> images,  BackgroundPace pace)?  $default,) {final _that = this;
switch (_that) {
case _BackgroundGroup() when $default != null:
return $default(_that.images,_that.pace);case _:
  return null;

}
}

}

/// @nodoc


class _BackgroundGroup extends BackgroundGroup {
  const _BackgroundGroup({required  List<String> images, this.pace = BackgroundPace.oneMinute}): _images = images,super._();
  

 final  List<String> _images;
@override List<String> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

@override@JsonKey() final  BackgroundPace pace;

/// Create a copy of BackgroundGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackgroundGroupCopyWith<_BackgroundGroup> get copyWith => __$BackgroundGroupCopyWithImpl<_BackgroundGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackgroundGroup&&const DeepCollectionEquality().equals(other.images, _images)&&(identical(other.pace, pace) || other.pace == pace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_images),pace);
}

@override
String toString() {
    return 'BackgroundGroup(images: $images, pace: $pace)';
}


}

/// @nodoc
abstract mixin class _$BackgroundGroupCopyWith<$Res> implements $BackgroundGroupCopyWith<$Res> {
  factory _$BackgroundGroupCopyWith(_BackgroundGroup value, $Res Function(_BackgroundGroup) _then) = __$BackgroundGroupCopyWithImpl;
@override @useResult
$Res call({
 List<String> images, BackgroundPace pace
});




}
/// @nodoc
class __$BackgroundGroupCopyWithImpl<$Res>
    implements _$BackgroundGroupCopyWith<$Res> {
  __$BackgroundGroupCopyWithImpl(this._self, this._then);

  final _BackgroundGroup _self;
  final $Res Function(_BackgroundGroup) _then;

/// Create a copy of BackgroundGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? images = null,Object? pace = null,}) {
  return _then(_BackgroundGroup(
images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<String>,pace: null == pace ? _self.pace : pace // ignore: cast_nullable_to_non_nullable
as BackgroundPace,
  ));
}


}

// dart format on
