// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sermon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Sermon {

 String get topic; String get preacher; PreacherTitle? get title; CardDesign get design; PointsMode get pointsMode; List<SermonPoint> get points;
/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SermonCopyWith<Sermon> get copyWith => _$SermonCopyWithImpl<Sermon>(this as Sermon, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Sermon;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sermon&&(identical(other.topic, _this.topic) || other.topic == _this.topic)&&(identical(other.preacher, _this.preacher) || other.preacher == _this.preacher)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.design, _this.design) || other.design == _this.design)&&(identical(other.pointsMode, _this.pointsMode) || other.pointsMode == _this.pointsMode)&&const DeepCollectionEquality().equals(other.points, _this.points));
}


@override
int get hashCode {
  final _this = this as Sermon;
  return Object.hash(runtimeType,_this.topic,_this.preacher,_this.title,_this.design,_this.pointsMode,const DeepCollectionEquality().hash(_this.points));
}

@override
String toString() {
  final _this = this as Sermon;
  return 'Sermon(topic: ${_this.topic}, preacher: ${_this.preacher}, title: ${_this.title}, design: ${_this.design}, pointsMode: ${_this.pointsMode}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $SermonCopyWith<$Res>  {
  factory $SermonCopyWith(Sermon value, $Res Function(Sermon) _then) = _$SermonCopyWithImpl;
@useResult
$Res call({
 String topic, String preacher, PreacherTitle? title, CardDesign design, PointsMode pointsMode, List<SermonPoint> points
});




}
/// @nodoc
class _$SermonCopyWithImpl<$Res>
    implements $SermonCopyWith<$Res> {
  _$SermonCopyWithImpl(this._self, this._then);

  final Sermon _self;
  final $Res Function(Sermon) _then;

/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? topic = null,Object? preacher = null,Object? title = freezed,Object? design = null,Object? pointsMode = null,Object? points = null,}) {
  return _then(Sermon(
topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,preacher: null == preacher ? _self.preacher : preacher // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as PreacherTitle?,design: null == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as CardDesign,pointsMode: null == pointsMode ? _self.pointsMode : pointsMode // ignore: cast_nullable_to_non_nullable
as PointsMode,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<SermonPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [Sermon].
extension SermonPatterns on Sermon {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sermon value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sermon() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sermon value)  $default,){
final _that = this;
switch (_that) {
case _Sermon():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sermon value)?  $default,){
final _that = this;
switch (_that) {
case _Sermon() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String topic,  String preacher,  PreacherTitle? title,  CardDesign design,  PointsMode pointsMode,  List<SermonPoint> points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sermon() when $default != null:
return $default(_that.topic,_that.preacher,_that.title,_that.design,_that.pointsMode,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String topic,  String preacher,  PreacherTitle? title,  CardDesign design,  PointsMode pointsMode,  List<SermonPoint> points)  $default,) {final _that = this;
switch (_that) {
case _Sermon():
return $default(_that.topic,_that.preacher,_that.title,_that.design,_that.pointsMode,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String topic,  String preacher,  PreacherTitle? title,  CardDesign design,  PointsMode pointsMode,  List<SermonPoint> points)?  $default,) {final _that = this;
switch (_that) {
case _Sermon() when $default != null:
return $default(_that.topic,_that.preacher,_that.title,_that.design,_that.pointsMode,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _Sermon extends Sermon {
  const _Sermon({this.topic = '', this.preacher = '', this.title, this.design = CardDesign.classic, this.pointsMode = PointsMode.adding,  List<SermonPoint> points = const <SermonPoint>[]}): _points = points,super._();
  

@override@JsonKey() final  String topic;
@override@JsonKey() final  String preacher;
@override final  PreacherTitle? title;
@override@JsonKey() final  CardDesign design;
@override@JsonKey() final  PointsMode pointsMode;
 final  List<SermonPoint> _points;
@override@JsonKey() List<SermonPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SermonCopyWith<_Sermon> get copyWith => __$SermonCopyWithImpl<_Sermon>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sermon&&(identical(other.topic, topic) || other.topic == topic)&&(identical(other.preacher, preacher) || other.preacher == preacher)&&(identical(other.title, title) || other.title == title)&&(identical(other.design, design) || other.design == design)&&(identical(other.pointsMode, pointsMode) || other.pointsMode == pointsMode)&&const DeepCollectionEquality().equals(other.points, _points));
}


@override
int get hashCode {
    return Object.hash(runtimeType,topic,preacher,title,design,pointsMode,const DeepCollectionEquality().hash(_points));
}

@override
String toString() {
    return 'Sermon(topic: $topic, preacher: $preacher, title: $title, design: $design, pointsMode: $pointsMode, points: $points)';
}


}

/// @nodoc
abstract mixin class _$SermonCopyWith<$Res> implements $SermonCopyWith<$Res> {
  factory _$SermonCopyWith(_Sermon value, $Res Function(_Sermon) _then) = __$SermonCopyWithImpl;
@override @useResult
$Res call({
 String topic, String preacher, PreacherTitle? title, CardDesign design, PointsMode pointsMode, List<SermonPoint> points
});




}
/// @nodoc
class __$SermonCopyWithImpl<$Res>
    implements _$SermonCopyWith<$Res> {
  __$SermonCopyWithImpl(this._self, this._then);

  final _Sermon _self;
  final $Res Function(_Sermon) _then;

/// Create a copy of Sermon
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? topic = null,Object? preacher = null,Object? title = freezed,Object? design = null,Object? pointsMode = null,Object? points = null,}) {
  return _then(_Sermon(
topic: null == topic ? _self.topic : topic // ignore: cast_nullable_to_non_nullable
as String,preacher: null == preacher ? _self.preacher : preacher // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as PreacherTitle?,design: null == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as CardDesign,pointsMode: null == pointsMode ? _self.pointsMode : pointsMode // ignore: cast_nullable_to_non_nullable
as PointsMode,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<SermonPoint>,
  ));
}


}

// dart format on
