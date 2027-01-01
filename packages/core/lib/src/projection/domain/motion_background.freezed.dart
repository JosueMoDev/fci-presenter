// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'motion_background.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MotionBackground {

 BackgroundMotion get motion; Tempo get tempo;
/// Create a copy of MotionBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MotionBackgroundCopyWith<MotionBackground> get copyWith => _$MotionBackgroundCopyWithImpl<MotionBackground>(this as MotionBackground, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MotionBackground;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MotionBackground&&(identical(other.motion, _this.motion) || other.motion == _this.motion)&&(identical(other.tempo, _this.tempo) || other.tempo == _this.tempo));
}


@override
int get hashCode {
  final _this = this as MotionBackground;
  return Object.hash(runtimeType,_this.motion,_this.tempo);
}

@override
String toString() {
  final _this = this as MotionBackground;
  return 'MotionBackground(motion: ${_this.motion}, tempo: ${_this.tempo})';
}


}

/// @nodoc
abstract mixin class $MotionBackgroundCopyWith<$Res>  {
  factory $MotionBackgroundCopyWith(MotionBackground value, $Res Function(MotionBackground) _then) = _$MotionBackgroundCopyWithImpl;
@useResult
$Res call({
 BackgroundMotion motion, Tempo tempo
});


$TempoCopyWith<$Res> get tempo;

}
/// @nodoc
class _$MotionBackgroundCopyWithImpl<$Res>
    implements $MotionBackgroundCopyWith<$Res> {
  _$MotionBackgroundCopyWithImpl(this._self, this._then);

  final MotionBackground _self;
  final $Res Function(MotionBackground) _then;

/// Create a copy of MotionBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? motion = null,Object? tempo = null,}) {
  return _then(MotionBackground(
motion: null == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as BackgroundMotion,tempo: null == tempo ? _self.tempo : tempo // ignore: cast_nullable_to_non_nullable
as Tempo,
  ));
}
/// Create a copy of MotionBackground
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TempoCopyWith<$Res> get tempo {
  
  return $TempoCopyWith<$Res>(_self.tempo, (value) {
    return _then(_self.copyWith(tempo: value));
  });
}
}


/// Adds pattern-matching-related methods to [MotionBackground].
extension MotionBackgroundPatterns on MotionBackground {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MotionBackground value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MotionBackground() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MotionBackground value)  $default,){
final _that = this;
switch (_that) {
case _MotionBackground():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MotionBackground value)?  $default,){
final _that = this;
switch (_that) {
case _MotionBackground() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BackgroundMotion motion,  Tempo tempo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MotionBackground() when $default != null:
return $default(_that.motion,_that.tempo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BackgroundMotion motion,  Tempo tempo)  $default,) {final _that = this;
switch (_that) {
case _MotionBackground():
return $default(_that.motion,_that.tempo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BackgroundMotion motion,  Tempo tempo)?  $default,) {final _that = this;
switch (_that) {
case _MotionBackground() when $default != null:
return $default(_that.motion,_that.tempo);case _:
  return null;

}
}

}

/// @nodoc


class _MotionBackground extends MotionBackground {
  const _MotionBackground({required this.motion, required this.tempo}): super._();
  

@override final  BackgroundMotion motion;
@override final  Tempo tempo;

/// Create a copy of MotionBackground
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MotionBackgroundCopyWith<_MotionBackground> get copyWith => __$MotionBackgroundCopyWithImpl<_MotionBackground>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MotionBackground&&(identical(other.motion, motion) || other.motion == motion)&&(identical(other.tempo, tempo) || other.tempo == tempo));
}


@override
int get hashCode {
    return Object.hash(runtimeType,motion,tempo);
}

@override
String toString() {
    return 'MotionBackground(motion: $motion, tempo: $tempo)';
}


}

/// @nodoc
abstract mixin class _$MotionBackgroundCopyWith<$Res> implements $MotionBackgroundCopyWith<$Res> {
  factory _$MotionBackgroundCopyWith(_MotionBackground value, $Res Function(_MotionBackground) _then) = __$MotionBackgroundCopyWithImpl;
@override @useResult
$Res call({
 BackgroundMotion motion, Tempo tempo
});


@override $TempoCopyWith<$Res> get tempo;

}
/// @nodoc
class __$MotionBackgroundCopyWithImpl<$Res>
    implements _$MotionBackgroundCopyWith<$Res> {
  __$MotionBackgroundCopyWithImpl(this._self, this._then);

  final _MotionBackground _self;
  final $Res Function(_MotionBackground) _then;

/// Create a copy of MotionBackground
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? motion = null,Object? tempo = null,}) {
  return _then(_MotionBackground(
motion: null == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as BackgroundMotion,tempo: null == tempo ? _self.tempo : tempo // ignore: cast_nullable_to_non_nullable
as Tempo,
  ));
}

/// Create a copy of MotionBackground
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TempoCopyWith<$Res> get tempo {
  
  return $TempoCopyWith<$Res>(_self.tempo, (value) {
    return _then(_self.copyWith(tempo: value));
  });
}
}

// dart format on
