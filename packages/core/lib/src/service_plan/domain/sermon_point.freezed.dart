// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sermon_point.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SermonPoint {

 String get id; String get text; String get detail;
/// Create a copy of SermonPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SermonPointCopyWith<SermonPoint> get copyWith => _$SermonPointCopyWithImpl<SermonPoint>(this as SermonPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SermonPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SermonPoint&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}


@override
int get hashCode {
  final _this = this as SermonPoint;
  return Object.hash(runtimeType,_this.id,_this.text,_this.detail);
}

@override
String toString() {
  final _this = this as SermonPoint;
  return 'SermonPoint(id: ${_this.id}, text: ${_this.text}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $SermonPointCopyWith<$Res>  {
  factory $SermonPointCopyWith(SermonPoint value, $Res Function(SermonPoint) _then) = _$SermonPointCopyWithImpl;
@useResult
$Res call({
 String id, String text, String detail
});




}
/// @nodoc
class _$SermonPointCopyWithImpl<$Res>
    implements $SermonPointCopyWith<$Res> {
  _$SermonPointCopyWithImpl(this._self, this._then);

  final SermonPoint _self;
  final $Res Function(SermonPoint) _then;

/// Create a copy of SermonPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? detail = null,}) {
  return _then(SermonPoint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SermonPoint].
extension SermonPointPatterns on SermonPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SermonPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SermonPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SermonPoint value)  $default,){
final _that = this;
switch (_that) {
case _SermonPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SermonPoint value)?  $default,){
final _that = this;
switch (_that) {
case _SermonPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String text,  String detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SermonPoint() when $default != null:
return $default(_that.id,_that.text,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String text,  String detail)  $default,) {final _that = this;
switch (_that) {
case _SermonPoint():
return $default(_that.id,_that.text,_that.detail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String text,  String detail)?  $default,) {final _that = this;
switch (_that) {
case _SermonPoint() when $default != null:
return $default(_that.id,_that.text,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class _SermonPoint extends SermonPoint {
  const _SermonPoint({required this.id, required this.text, this.detail = ''}): super._();
  

@override final  String id;
@override final  String text;
@override@JsonKey() final  String detail;

/// Create a copy of SermonPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SermonPointCopyWith<_SermonPoint> get copyWith => __$SermonPointCopyWithImpl<_SermonPoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SermonPoint&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,detail);
}

@override
String toString() {
    return 'SermonPoint(id: $id, text: $text, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$SermonPointCopyWith<$Res> implements $SermonPointCopyWith<$Res> {
  factory _$SermonPointCopyWith(_SermonPoint value, $Res Function(_SermonPoint) _then) = __$SermonPointCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, String detail
});




}
/// @nodoc
class __$SermonPointCopyWithImpl<$Res>
    implements _$SermonPointCopyWith<$Res> {
  __$SermonPointCopyWithImpl(this._self, this._then);

  final _SermonPoint _self;
  final $Res Function(_SermonPoint) _then;

/// Create a copy of SermonPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? detail = null,}) {
  return _then(_SermonPoint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
