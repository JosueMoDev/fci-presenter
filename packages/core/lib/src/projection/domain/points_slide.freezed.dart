// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'points_slide.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SlidePoint {

 int get number; StyledText get text; List<StyledText> get subpoints; bool get isPast;
/// Create a copy of SlidePoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SlidePointCopyWith<SlidePoint> get copyWith => _$SlidePointCopyWithImpl<SlidePoint>(this as SlidePoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SlidePoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SlidePoint&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.subpoints, _this.subpoints)&&(identical(other.isPast, _this.isPast) || other.isPast == _this.isPast));
}


@override
int get hashCode {
  final _this = this as SlidePoint;
  return Object.hash(runtimeType,_this.number,_this.text,const DeepCollectionEquality().hash(_this.subpoints),_this.isPast);
}

@override
String toString() {
  final _this = this as SlidePoint;
  return 'SlidePoint(number: ${_this.number}, text: ${_this.text}, subpoints: ${_this.subpoints}, isPast: ${_this.isPast})';
}


}

/// @nodoc
abstract mixin class $SlidePointCopyWith<$Res>  {
  factory $SlidePointCopyWith(SlidePoint value, $Res Function(SlidePoint) _then) = _$SlidePointCopyWithImpl;
@useResult
$Res call({
 int number, StyledText text, List<StyledText> subpoints, bool isPast
});


$StyledTextCopyWith<$Res> get text;

}
/// @nodoc
class _$SlidePointCopyWithImpl<$Res>
    implements $SlidePointCopyWith<$Res> {
  _$SlidePointCopyWithImpl(this._self, this._then);

  final SlidePoint _self;
  final $Res Function(SlidePoint) _then;

/// Create a copy of SlidePoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = null,Object? text = null,Object? subpoints = null,Object? isPast = null,}) {
  return _then(SlidePoint(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as StyledText,subpoints: null == subpoints ? _self.subpoints : subpoints // ignore: cast_nullable_to_non_nullable
as List<StyledText>,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SlidePoint
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StyledTextCopyWith<$Res> get text {
  
  return $StyledTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}
}


/// Adds pattern-matching-related methods to [SlidePoint].
extension SlidePointPatterns on SlidePoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SlidePoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SlidePoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SlidePoint value)  $default,){
final _that = this;
switch (_that) {
case _SlidePoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SlidePoint value)?  $default,){
final _that = this;
switch (_that) {
case _SlidePoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int number,  StyledText text,  List<StyledText> subpoints,  bool isPast)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SlidePoint() when $default != null:
return $default(_that.number,_that.text,_that.subpoints,_that.isPast);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int number,  StyledText text,  List<StyledText> subpoints,  bool isPast)  $default,) {final _that = this;
switch (_that) {
case _SlidePoint():
return $default(_that.number,_that.text,_that.subpoints,_that.isPast);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int number,  StyledText text,  List<StyledText> subpoints,  bool isPast)?  $default,) {final _that = this;
switch (_that) {
case _SlidePoint() when $default != null:
return $default(_that.number,_that.text,_that.subpoints,_that.isPast);case _:
  return null;

}
}

}

/// @nodoc


class _SlidePoint implements SlidePoint {
  const _SlidePoint({required this.number, required this.text,  List<StyledText> subpoints = const <StyledText>[], this.isPast = false}): _subpoints = subpoints;
  

@override final  int number;
@override final  StyledText text;
 final  List<StyledText> _subpoints;
@override@JsonKey() List<StyledText> get subpoints {
  if (_subpoints is EqualUnmodifiableListView) return _subpoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subpoints);
}

@override@JsonKey() final  bool isPast;

/// Create a copy of SlidePoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SlidePointCopyWith<_SlidePoint> get copyWith => __$SlidePointCopyWithImpl<_SlidePoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SlidePoint&&(identical(other.number, number) || other.number == number)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.subpoints, _subpoints)&&(identical(other.isPast, isPast) || other.isPast == isPast));
}


@override
int get hashCode {
    return Object.hash(runtimeType,number,text,const DeepCollectionEquality().hash(_subpoints),isPast);
}

@override
String toString() {
    return 'SlidePoint(number: $number, text: $text, subpoints: $subpoints, isPast: $isPast)';
}


}

/// @nodoc
abstract mixin class _$SlidePointCopyWith<$Res> implements $SlidePointCopyWith<$Res> {
  factory _$SlidePointCopyWith(_SlidePoint value, $Res Function(_SlidePoint) _then) = __$SlidePointCopyWithImpl;
@override @useResult
$Res call({
 int number, StyledText text, List<StyledText> subpoints, bool isPast
});


@override $StyledTextCopyWith<$Res> get text;

}
/// @nodoc
class __$SlidePointCopyWithImpl<$Res>
    implements _$SlidePointCopyWith<$Res> {
  __$SlidePointCopyWithImpl(this._self, this._then);

  final _SlidePoint _self;
  final $Res Function(_SlidePoint) _then;

/// Create a copy of SlidePoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = null,Object? text = null,Object? subpoints = null,Object? isPast = null,}) {
  return _then(_SlidePoint(
number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as StyledText,subpoints: null == subpoints ? _self._subpoints : subpoints // ignore: cast_nullable_to_non_nullable
as List<StyledText>,isPast: null == isPast ? _self.isPast : isPast // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SlidePoint
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StyledTextCopyWith<$Res> get text {
  
  return $StyledTextCopyWith<$Res>(_self.text, (value) {
    return _then(_self.copyWith(text: value));
  });
}
}

/// @nodoc
mixin _$PointsSlide {

 PointsMode get mode; List<SlidePoint> get points; String get topic;
/// Create a copy of PointsSlide
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PointsSlideCopyWith<PointsSlide> get copyWith => _$PointsSlideCopyWithImpl<PointsSlide>(this as PointsSlide, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PointsSlide;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PointsSlide&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.topic, _this.topic) || other.topic == _this.topic));
}


@override
int get hashCode {
  final _this = this as PointsSlide;
  return Object.hash(runtimeType,_this.mode,const DeepCollectionEquality().hash(_this.points),_this.topic);
}

@override
String toString() {
  final _this = this as PointsSlide;
  return 'PointsSlide(mode: ${_this.mode}, points: ${_this.points}, topic: ${_this.topic})';
}


}

/// @nodoc
abstract mixin class $PointsSlideCopyWith<$Res>  {
  factory $PointsSlideCopyWith(PointsSlide value, $Res Function(PointsSlide) _then) = _$PointsSlideCopyWithImpl;
@useResult
$Res call({
 PointsMode mode, List<SlidePoint> points, String topic
});




}
/// @nodoc
class _$PointsSlideCopyWithImpl<$Res>
    implements $PointsSlideCopyWith<$Res> {
  _$PointsSlideCopyWithImpl(this._self, this._then);

  final PointsSlide _self;
  final $Res Function(PointsSlide) _then;

/// Create a copy of PointsSlide
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? points = null,Object? topic = null,}) {
  return _then(PointsSlide(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PointsMode,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<SlidePoint>,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PointsSlide].
extension PointsSlidePatterns on PointsSlide {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PointsSlide value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PointsSlide() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PointsSlide value)  $default,){
final _that = this;
switch (_that) {
case _PointsSlide():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PointsSlide value)?  $default,){
final _that = this;
switch (_that) {
case _PointsSlide() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PointsMode mode,  List<SlidePoint> points,  String topic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PointsSlide() when $default != null:
return $default(_that.mode,_that.points,_that.topic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PointsMode mode,  List<SlidePoint> points,  String topic)  $default,) {final _that = this;
switch (_that) {
case _PointsSlide():
return $default(_that.mode,_that.points,_that.topic);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PointsMode mode,  List<SlidePoint> points,  String topic)?  $default,) {final _that = this;
switch (_that) {
case _PointsSlide() when $default != null:
return $default(_that.mode,_that.points,_that.topic);case _:
  return null;

}
}

}

/// @nodoc


class _PointsSlide extends PointsSlide {
  const _PointsSlide({required this.mode, required  List<SlidePoint> points, this.topic = ''}): _points = points,super._();
  

@override final  PointsMode mode;
 final  List<SlidePoint> _points;
@override List<SlidePoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

@override@JsonKey() final  String topic;

/// Create a copy of PointsSlide
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PointsSlideCopyWith<_PointsSlide> get copyWith => __$PointsSlideCopyWithImpl<_PointsSlide>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PointsSlide&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.topic, topic) || other.topic == topic));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,const DeepCollectionEquality().hash(_points),topic);
}

@override
String toString() {
    return 'PointsSlide(mode: $mode, points: $points, topic: $topic)';
}


}

/// @nodoc
abstract mixin class _$PointsSlideCopyWith<$Res> implements $PointsSlideCopyWith<$Res> {
  factory _$PointsSlideCopyWith(_PointsSlide value, $Res Function(_PointsSlide) _then) = __$PointsSlideCopyWithImpl;
@override @useResult
$Res call({
 PointsMode mode, List<SlidePoint> points, String topic
});




}
/// @nodoc
class __$PointsSlideCopyWithImpl<$Res>
    implements _$PointsSlideCopyWith<$Res> {
  __$PointsSlideCopyWithImpl(this._self, this._then);

  final _PointsSlide _self;
  final $Res Function(_PointsSlide) _then;

/// Create a copy of PointsSlide
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? points = null,Object? topic = null,}) {
  return _then(_PointsSlide(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PointsMode,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<SlidePoint>,topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
