// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tempo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Tempo {

 DateTime get startedAt; double get beatsPerMinute; double get firstBeat;
/// Create a copy of Tempo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TempoCopyWith<Tempo> get copyWith => _$TempoCopyWithImpl<Tempo>(this as Tempo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Tempo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tempo&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.beatsPerMinute, _this.beatsPerMinute) || other.beatsPerMinute == _this.beatsPerMinute)&&(identical(other.firstBeat, _this.firstBeat) || other.firstBeat == _this.firstBeat));
}


@override
int get hashCode {
  final _this = this as Tempo;
  return Object.hash(runtimeType,_this.startedAt,_this.beatsPerMinute,_this.firstBeat);
}

@override
String toString() {
  final _this = this as Tempo;
  return 'Tempo(startedAt: ${_this.startedAt}, beatsPerMinute: ${_this.beatsPerMinute}, firstBeat: ${_this.firstBeat})';
}


}

/// @nodoc
abstract mixin class $TempoCopyWith<$Res>  {
  factory $TempoCopyWith(Tempo value, $Res Function(Tempo) _then) = _$TempoCopyWithImpl;
@useResult
$Res call({
 DateTime startedAt, double beatsPerMinute, double firstBeat
});




}
/// @nodoc
class _$TempoCopyWithImpl<$Res>
    implements $TempoCopyWith<$Res> {
  _$TempoCopyWithImpl(this._self, this._then);

  final Tempo _self;
  final $Res Function(Tempo) _then;

/// Create a copy of Tempo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startedAt = null,Object? beatsPerMinute = null,Object? firstBeat = null,}) {
  return _then(Tempo(
startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,beatsPerMinute: null == beatsPerMinute ? _self.beatsPerMinute : beatsPerMinute // ignore: cast_nullable_to_non_nullable
as double,firstBeat: null == firstBeat ? _self.firstBeat : firstBeat // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Tempo].
extension TempoPatterns on Tempo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tempo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tempo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tempo value)  $default,){
final _that = this;
switch (_that) {
case _Tempo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tempo value)?  $default,){
final _that = this;
switch (_that) {
case _Tempo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime startedAt,  double beatsPerMinute,  double firstBeat)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tempo() when $default != null:
return $default(_that.startedAt,_that.beatsPerMinute,_that.firstBeat);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime startedAt,  double beatsPerMinute,  double firstBeat)  $default,) {final _that = this;
switch (_that) {
case _Tempo():
return $default(_that.startedAt,_that.beatsPerMinute,_that.firstBeat);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime startedAt,  double beatsPerMinute,  double firstBeat)?  $default,) {final _that = this;
switch (_that) {
case _Tempo() when $default != null:
return $default(_that.startedAt,_that.beatsPerMinute,_that.firstBeat);case _:
  return null;

}
}

}

/// @nodoc


class _Tempo extends Tempo {
  const _Tempo({required this.startedAt, this.beatsPerMinute = Tempo.calmBeatsPerMinute, this.firstBeat = 0}): super._();
  

@override final  DateTime startedAt;
@override@JsonKey() final  double beatsPerMinute;
@override@JsonKey() final  double firstBeat;

/// Create a copy of Tempo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TempoCopyWith<_Tempo> get copyWith => __$TempoCopyWithImpl<_Tempo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tempo&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.beatsPerMinute, beatsPerMinute) || other.beatsPerMinute == beatsPerMinute)&&(identical(other.firstBeat, firstBeat) || other.firstBeat == firstBeat));
}


@override
int get hashCode {
    return Object.hash(runtimeType,startedAt,beatsPerMinute,firstBeat);
}

@override
String toString() {
    return 'Tempo(startedAt: $startedAt, beatsPerMinute: $beatsPerMinute, firstBeat: $firstBeat)';
}


}

/// @nodoc
abstract mixin class _$TempoCopyWith<$Res> implements $TempoCopyWith<$Res> {
  factory _$TempoCopyWith(_Tempo value, $Res Function(_Tempo) _then) = __$TempoCopyWithImpl;
@override @useResult
$Res call({
 DateTime startedAt, double beatsPerMinute, double firstBeat
});




}
/// @nodoc
class __$TempoCopyWithImpl<$Res>
    implements _$TempoCopyWith<$Res> {
  __$TempoCopyWithImpl(this._self, this._then);

  final _Tempo _self;
  final $Res Function(_Tempo) _then;

/// Create a copy of Tempo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startedAt = null,Object? beatsPerMinute = null,Object? firstBeat = null,}) {
  return _then(_Tempo(
startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,beatsPerMinute: null == beatsPerMinute ? _self.beatsPerMinute : beatsPerMinute // ignore: cast_nullable_to_non_nullable
as double,firstBeat: null == firstBeat ? _self.firstBeat : firstBeat // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
