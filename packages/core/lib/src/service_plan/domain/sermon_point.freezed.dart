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

 String get id; String get text; List<TextMark> get marks; List<StyledText> get subpoints;
/// Create a copy of SermonPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SermonPointCopyWith<SermonPoint> get copyWith => _$SermonPointCopyWithImpl<SermonPoint>(this as SermonPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SermonPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SermonPoint&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.marks, _this.marks)&&const DeepCollectionEquality().equals(other.subpoints, _this.subpoints));
}


@override
int get hashCode {
  final _this = this as SermonPoint;
  return Object.hash(runtimeType,_this.id,_this.text,const DeepCollectionEquality().hash(_this.marks),const DeepCollectionEquality().hash(_this.subpoints));
}

@override
String toString() {
  final _this = this as SermonPoint;
  return 'SermonPoint(id: ${_this.id}, text: ${_this.text}, marks: ${_this.marks}, subpoints: ${_this.subpoints})';
}


}

/// @nodoc
abstract mixin class $SermonPointCopyWith<$Res>  {
  factory $SermonPointCopyWith(SermonPoint value, $Res Function(SermonPoint) _then) = _$SermonPointCopyWithImpl;
@useResult
$Res call({
 String id, String text, List<TextMark> marks, List<StyledText> subpoints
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? marks = null,Object? subpoints = null,}) {
  return _then(SermonPoint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<TextMark>,subpoints: null == subpoints ? _self.subpoints : subpoints // ignore: cast_nullable_to_non_nullable
as List<StyledText>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String text,  List<TextMark> marks,  List<StyledText> subpoints)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SermonPoint() when $default != null:
return $default(_that.id,_that.text,_that.marks,_that.subpoints);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String text,  List<TextMark> marks,  List<StyledText> subpoints)  $default,) {final _that = this;
switch (_that) {
case _SermonPoint():
return $default(_that.id,_that.text,_that.marks,_that.subpoints);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String text,  List<TextMark> marks,  List<StyledText> subpoints)?  $default,) {final _that = this;
switch (_that) {
case _SermonPoint() when $default != null:
return $default(_that.id,_that.text,_that.marks,_that.subpoints);case _:
  return null;

}
}

}

/// @nodoc


class _SermonPoint extends SermonPoint {
  const _SermonPoint({required this.id, required this.text,  List<TextMark> marks = const <TextMark>[],  List<StyledText> subpoints = const <StyledText>[]}): _marks = marks,_subpoints = subpoints,super._();
  

@override final  String id;
@override final  String text;
 final  List<TextMark> _marks;
@override@JsonKey() List<TextMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

 final  List<StyledText> _subpoints;
@override@JsonKey() List<StyledText> get subpoints {
  if (_subpoints is EqualUnmodifiableListView) return _subpoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subpoints);
}


/// Create a copy of SermonPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SermonPointCopyWith<_SermonPoint> get copyWith => __$SermonPointCopyWithImpl<_SermonPoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SermonPoint&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.marks, _marks)&&const DeepCollectionEquality().equals(other.subpoints, _subpoints));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,const DeepCollectionEquality().hash(_marks),const DeepCollectionEquality().hash(_subpoints));
}

@override
String toString() {
    return 'SermonPoint(id: $id, text: $text, marks: $marks, subpoints: $subpoints)';
}


}

/// @nodoc
abstract mixin class _$SermonPointCopyWith<$Res> implements $SermonPointCopyWith<$Res> {
  factory _$SermonPointCopyWith(_SermonPoint value, $Res Function(_SermonPoint) _then) = __$SermonPointCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, List<TextMark> marks, List<StyledText> subpoints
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? marks = null,Object? subpoints = null,}) {
  return _then(_SermonPoint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<TextMark>,subpoints: null == subpoints ? _self._subpoints : subpoints // ignore: cast_nullable_to_non_nullable
as List<StyledText>,
  ));
}


}

// dart format on
