// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'service_clock.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServiceClock {

 ClockKind get kind; int get length; bool get isStarted; Duration get counted; DateTime? get runningSince;
/// Create a copy of ServiceClock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceClockCopyWith<ServiceClock> get copyWith => _$ServiceClockCopyWithImpl<ServiceClock>(this as ServiceClock, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServiceClock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceClock&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.length, _this.length) || other.length == _this.length)&&(identical(other.isStarted, _this.isStarted) || other.isStarted == _this.isStarted)&&(identical(other.counted, _this.counted) || other.counted == _this.counted)&&(identical(other.runningSince, _this.runningSince) || other.runningSince == _this.runningSince));
}


@override
int get hashCode {
  final _this = this as ServiceClock;
  return Object.hash(runtimeType,_this.kind,_this.length,_this.isStarted,_this.counted,_this.runningSince);
}

@override
String toString() {
  final _this = this as ServiceClock;
  return 'ServiceClock(kind: ${_this.kind}, length: ${_this.length}, isStarted: ${_this.isStarted}, counted: ${_this.counted}, runningSince: ${_this.runningSince})';
}


}

/// @nodoc
abstract mixin class $ServiceClockCopyWith<$Res>  {
  factory $ServiceClockCopyWith(ServiceClock value, $Res Function(ServiceClock) _then) = _$ServiceClockCopyWithImpl;
@useResult
$Res call({
 ClockKind kind, int length, bool isStarted, Duration counted, DateTime? runningSince
});




}
/// @nodoc
class _$ServiceClockCopyWithImpl<$Res>
    implements $ServiceClockCopyWith<$Res> {
  _$ServiceClockCopyWithImpl(this._self, this._then);

  final ServiceClock _self;
  final $Res Function(ServiceClock) _then;

/// Create a copy of ServiceClock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? length = null,Object? isStarted = null,Object? counted = null,Object? runningSince = freezed,}) {
  return _then(ServiceClock(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ClockKind,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as int,isStarted: null == isStarted ? _self.isStarted : isStarted // ignore: cast_nullable_to_non_nullable
as bool,counted: null == counted ? _self.counted : counted // ignore: cast_nullable_to_non_nullable
as Duration,runningSince: freezed == runningSince ? _self.runningSince : runningSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceClock].
extension ServiceClockPatterns on ServiceClock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceClock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceClock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceClock value)  $default,){
final _that = this;
switch (_that) {
case _ServiceClock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceClock value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceClock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ClockKind kind,  int length,  bool isStarted,  Duration counted,  DateTime? runningSince)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceClock() when $default != null:
return $default(_that.kind,_that.length,_that.isStarted,_that.counted,_that.runningSince);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ClockKind kind,  int length,  bool isStarted,  Duration counted,  DateTime? runningSince)  $default,) {final _that = this;
switch (_that) {
case _ServiceClock():
return $default(_that.kind,_that.length,_that.isStarted,_that.counted,_that.runningSince);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ClockKind kind,  int length,  bool isStarted,  Duration counted,  DateTime? runningSince)?  $default,) {final _that = this;
switch (_that) {
case _ServiceClock() when $default != null:
return $default(_that.kind,_that.length,_that.isStarted,_that.counted,_that.runningSince);case _:
  return null;

}
}

}

/// @nodoc


class _ServiceClock extends ServiceClock {
  const _ServiceClock({this.kind = ClockKind.timer, this.length = 0, this.isStarted = false, this.counted = Duration.zero, this.runningSince}): super._();
  

@override@JsonKey() final  ClockKind kind;
@override@JsonKey() final  int length;
@override@JsonKey() final  bool isStarted;
@override@JsonKey() final  Duration counted;
@override final  DateTime? runningSince;

/// Create a copy of ServiceClock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceClockCopyWith<_ServiceClock> get copyWith => __$ServiceClockCopyWithImpl<_ServiceClock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceClock&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.length, length) || other.length == length)&&(identical(other.isStarted, isStarted) || other.isStarted == isStarted)&&(identical(other.counted, counted) || other.counted == counted)&&(identical(other.runningSince, runningSince) || other.runningSince == runningSince));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,length,isStarted,counted,runningSince);
}

@override
String toString() {
    return 'ServiceClock(kind: $kind, length: $length, isStarted: $isStarted, counted: $counted, runningSince: $runningSince)';
}


}

/// @nodoc
abstract mixin class _$ServiceClockCopyWith<$Res> implements $ServiceClockCopyWith<$Res> {
  factory _$ServiceClockCopyWith(_ServiceClock value, $Res Function(_ServiceClock) _then) = __$ServiceClockCopyWithImpl;
@override @useResult
$Res call({
 ClockKind kind, int length, bool isStarted, Duration counted, DateTime? runningSince
});




}
/// @nodoc
class __$ServiceClockCopyWithImpl<$Res>
    implements _$ServiceClockCopyWith<$Res> {
  __$ServiceClockCopyWithImpl(this._self, this._then);

  final _ServiceClock _self;
  final $Res Function(_ServiceClock) _then;

/// Create a copy of ServiceClock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? length = null,Object? isStarted = null,Object? counted = null,Object? runningSince = freezed,}) {
  return _then(_ServiceClock(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ClockKind,length: null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as int,isStarted: null == isStarted ? _self.isStarted : isStarted // ignore: cast_nullable_to_non_nullable
as bool,counted: null == counted ? _self.counted : counted // ignore: cast_nullable_to_non_nullable
as Duration,runningSince: freezed == runningSince ? _self.runningSince : runningSince // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
