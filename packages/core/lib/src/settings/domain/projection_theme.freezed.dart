// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'projection_theme.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProjectionTheme {

 TextFamily get family; TextThickness get thickness; TextScale get scale; TextTone get tone; TextPlacement get placement; bool get hasShadow;
/// Create a copy of ProjectionTheme
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectionThemeCopyWith<ProjectionTheme> get copyWith => _$ProjectionThemeCopyWithImpl<ProjectionTheme>(this as ProjectionTheme, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProjectionTheme;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectionTheme&&(identical(other.family, _this.family) || other.family == _this.family)&&(identical(other.thickness, _this.thickness) || other.thickness == _this.thickness)&&(identical(other.scale, _this.scale) || other.scale == _this.scale)&&(identical(other.tone, _this.tone) || other.tone == _this.tone)&&(identical(other.placement, _this.placement) || other.placement == _this.placement)&&(identical(other.hasShadow, _this.hasShadow) || other.hasShadow == _this.hasShadow));
}


@override
int get hashCode {
  final _this = this as ProjectionTheme;
  return Object.hash(runtimeType,_this.family,_this.thickness,_this.scale,_this.tone,_this.placement,_this.hasShadow);
}

@override
String toString() {
  final _this = this as ProjectionTheme;
  return 'ProjectionTheme(family: ${_this.family}, thickness: ${_this.thickness}, scale: ${_this.scale}, tone: ${_this.tone}, placement: ${_this.placement}, hasShadow: ${_this.hasShadow})';
}


}

/// @nodoc
abstract mixin class $ProjectionThemeCopyWith<$Res>  {
  factory $ProjectionThemeCopyWith(ProjectionTheme value, $Res Function(ProjectionTheme) _then) = _$ProjectionThemeCopyWithImpl;
@useResult
$Res call({
 TextFamily family, TextThickness thickness, TextScale scale, TextTone tone, TextPlacement placement, bool hasShadow
});




}
/// @nodoc
class _$ProjectionThemeCopyWithImpl<$Res>
    implements $ProjectionThemeCopyWith<$Res> {
  _$ProjectionThemeCopyWithImpl(this._self, this._then);

  final ProjectionTheme _self;
  final $Res Function(ProjectionTheme) _then;

/// Create a copy of ProjectionTheme
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? family = null,Object? thickness = null,Object? scale = null,Object? tone = null,Object? placement = null,Object? hasShadow = null,}) {
  return _then(ProjectionTheme(
family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as TextFamily,thickness: null == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as TextThickness,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as TextScale,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as TextTone,placement: null == placement ? _self.placement : placement // ignore: cast_nullable_to_non_nullable
as TextPlacement,hasShadow: null == hasShadow ? _self.hasShadow : hasShadow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectionTheme].
extension ProjectionThemePatterns on ProjectionTheme {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectionTheme value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectionTheme() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectionTheme value)  $default,){
final _that = this;
switch (_that) {
case _ProjectionTheme():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectionTheme value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectionTheme() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TextFamily family,  TextThickness thickness,  TextScale scale,  TextTone tone,  TextPlacement placement,  bool hasShadow)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectionTheme() when $default != null:
return $default(_that.family,_that.thickness,_that.scale,_that.tone,_that.placement,_that.hasShadow);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TextFamily family,  TextThickness thickness,  TextScale scale,  TextTone tone,  TextPlacement placement,  bool hasShadow)  $default,) {final _that = this;
switch (_that) {
case _ProjectionTheme():
return $default(_that.family,_that.thickness,_that.scale,_that.tone,_that.placement,_that.hasShadow);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TextFamily family,  TextThickness thickness,  TextScale scale,  TextTone tone,  TextPlacement placement,  bool hasShadow)?  $default,) {final _that = this;
switch (_that) {
case _ProjectionTheme() when $default != null:
return $default(_that.family,_that.thickness,_that.scale,_that.tone,_that.placement,_that.hasShadow);case _:
  return null;

}
}

}

/// @nodoc


class _ProjectionTheme extends ProjectionTheme {
  const _ProjectionTheme({this.family = TextFamily.sans, this.thickness = TextThickness.regular, this.scale = TextScale.large, this.tone = TextTone.white, this.placement = TextPlacement.center, this.hasShadow = false}): super._();
  

@override@JsonKey() final  TextFamily family;
@override@JsonKey() final  TextThickness thickness;
@override@JsonKey() final  TextScale scale;
@override@JsonKey() final  TextTone tone;
@override@JsonKey() final  TextPlacement placement;
@override@JsonKey() final  bool hasShadow;

/// Create a copy of ProjectionTheme
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectionThemeCopyWith<_ProjectionTheme> get copyWith => __$ProjectionThemeCopyWithImpl<_ProjectionTheme>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectionTheme&&(identical(other.family, family) || other.family == family)&&(identical(other.thickness, thickness) || other.thickness == thickness)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.placement, placement) || other.placement == placement)&&(identical(other.hasShadow, hasShadow) || other.hasShadow == hasShadow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,family,thickness,scale,tone,placement,hasShadow);
}

@override
String toString() {
    return 'ProjectionTheme(family: $family, thickness: $thickness, scale: $scale, tone: $tone, placement: $placement, hasShadow: $hasShadow)';
}


}

/// @nodoc
abstract mixin class _$ProjectionThemeCopyWith<$Res> implements $ProjectionThemeCopyWith<$Res> {
  factory _$ProjectionThemeCopyWith(_ProjectionTheme value, $Res Function(_ProjectionTheme) _then) = __$ProjectionThemeCopyWithImpl;
@override @useResult
$Res call({
 TextFamily family, TextThickness thickness, TextScale scale, TextTone tone, TextPlacement placement, bool hasShadow
});




}
/// @nodoc
class __$ProjectionThemeCopyWithImpl<$Res>
    implements _$ProjectionThemeCopyWith<$Res> {
  __$ProjectionThemeCopyWithImpl(this._self, this._then);

  final _ProjectionTheme _self;
  final $Res Function(_ProjectionTheme) _then;

/// Create a copy of ProjectionTheme
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? family = null,Object? thickness = null,Object? scale = null,Object? tone = null,Object? placement = null,Object? hasShadow = null,}) {
  return _then(_ProjectionTheme(
family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as TextFamily,thickness: null == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as TextThickness,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as TextScale,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as TextTone,placement: null == placement ? _self.placement : placement // ignore: cast_nullable_to_non_nullable
as TextPlacement,hasShadow: null == hasShadow ? _self.hasShadow : hasShadow // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
