// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fragment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Fragment {

 String get id; String get text; String? get citation; String? get attribution; FragmentLayout get layout; Picture? get picture; String? get video; List<String> get names; CardDesign get design; PointsSlide? get points;
/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FragmentCopyWith<Fragment> get copyWith => _$FragmentCopyWithImpl<Fragment>(this as Fragment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Fragment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Fragment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.citation, _this.citation) || other.citation == _this.citation)&&(identical(other.attribution, _this.attribution) || other.attribution == _this.attribution)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.picture, _this.picture) || other.picture == _this.picture)&&(identical(other.video, _this.video) || other.video == _this.video)&&const DeepCollectionEquality().equals(other.names, _this.names)&&(identical(other.design, _this.design) || other.design == _this.design)&&(identical(other.points, _this.points) || other.points == _this.points));
}


@override
int get hashCode {
  final _this = this as Fragment;
  return Object.hash(runtimeType,_this.id,_this.text,_this.citation,_this.attribution,_this.layout,_this.picture,_this.video,const DeepCollectionEquality().hash(_this.names),_this.design,_this.points);
}

@override
String toString() {
  final _this = this as Fragment;
  return 'Fragment(id: ${_this.id}, text: ${_this.text}, citation: ${_this.citation}, attribution: ${_this.attribution}, layout: ${_this.layout}, picture: ${_this.picture}, video: ${_this.video}, names: ${_this.names}, design: ${_this.design}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $FragmentCopyWith<$Res>  {
  factory $FragmentCopyWith(Fragment value, $Res Function(Fragment) _then) = _$FragmentCopyWithImpl;
@useResult
$Res call({
 String id, String text, String? citation, String? attribution, FragmentLayout layout, Picture? picture, String? video, List<String> names, CardDesign design, PointsSlide? points
});


$PictureCopyWith<$Res>? get picture;$PointsSlideCopyWith<$Res>? get points;

}
/// @nodoc
class _$FragmentCopyWithImpl<$Res>
    implements $FragmentCopyWith<$Res> {
  _$FragmentCopyWithImpl(this._self, this._then);

  final Fragment _self;
  final $Res Function(Fragment) _then;

/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? citation = freezed,Object? attribution = freezed,Object? layout = null,Object? picture = freezed,Object? video = freezed,Object? names = null,Object? design = null,Object? points = freezed,}) {
  return _then(Fragment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,citation: freezed == citation ? _self.citation : citation // ignore: cast_nullable_to_non_nullable
as String?,attribution: freezed == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String?,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as FragmentLayout,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as Picture?,video: freezed == video ? _self.video : video // ignore: cast_nullable_to_non_nullable
as String?,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as List<String>,design: null == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as CardDesign,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as PointsSlide?,
  ));
}
/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PictureCopyWith<$Res>? get picture {
    if (_self.picture == null) {
    return null;
  }

  return $PictureCopyWith<$Res>(_self.picture!, (value) {
    return _then(_self.copyWith(picture: value));
  });
}/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PointsSlideCopyWith<$Res>? get points {
    if (_self.points == null) {
    return null;
  }

  return $PointsSlideCopyWith<$Res>(_self.points!, (value) {
    return _then(_self.copyWith(points: value));
  });
}
}


/// Adds pattern-matching-related methods to [Fragment].
extension FragmentPatterns on Fragment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Fragment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Fragment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Fragment value)  $default,){
final _that = this;
switch (_that) {
case _Fragment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Fragment value)?  $default,){
final _that = this;
switch (_that) {
case _Fragment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String text,  String? citation,  String? attribution,  FragmentLayout layout,  Picture? picture,  String? video,  List<String> names,  CardDesign design,  PointsSlide? points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Fragment() when $default != null:
return $default(_that.id,_that.text,_that.citation,_that.attribution,_that.layout,_that.picture,_that.video,_that.names,_that.design,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String text,  String? citation,  String? attribution,  FragmentLayout layout,  Picture? picture,  String? video,  List<String> names,  CardDesign design,  PointsSlide? points)  $default,) {final _that = this;
switch (_that) {
case _Fragment():
return $default(_that.id,_that.text,_that.citation,_that.attribution,_that.layout,_that.picture,_that.video,_that.names,_that.design,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String text,  String? citation,  String? attribution,  FragmentLayout layout,  Picture? picture,  String? video,  List<String> names,  CardDesign design,  PointsSlide? points)?  $default,) {final _that = this;
switch (_that) {
case _Fragment() when $default != null:
return $default(_that.id,_that.text,_that.citation,_that.attribution,_that.layout,_that.picture,_that.video,_that.names,_that.design,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _Fragment implements Fragment {
  const _Fragment({required this.id, required this.text, this.citation, this.attribution, this.layout = FragmentLayout.full, this.picture, this.video,  List<String> names = const <String>[], this.design = CardDesign.classic, this.points}): _names = names;
  

@override final  String id;
@override final  String text;
@override final  String? citation;
@override final  String? attribution;
@override@JsonKey() final  FragmentLayout layout;
@override final  Picture? picture;
@override final  String? video;
 final  List<String> _names;
@override@JsonKey() List<String> get names {
  if (_names is EqualUnmodifiableListView) return _names;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_names);
}

@override@JsonKey() final  CardDesign design;
@override final  PointsSlide? points;

/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FragmentCopyWith<_Fragment> get copyWith => __$FragmentCopyWithImpl<_Fragment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Fragment&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.citation, citation) || other.citation == citation)&&(identical(other.attribution, attribution) || other.attribution == attribution)&&(identical(other.layout, layout) || other.layout == layout)&&(identical(other.picture, picture) || other.picture == picture)&&(identical(other.video, video) || other.video == video)&&const DeepCollectionEquality().equals(other.names, _names)&&(identical(other.design, design) || other.design == design)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,citation,attribution,layout,picture,video,const DeepCollectionEquality().hash(_names),design,points);
}

@override
String toString() {
    return 'Fragment(id: $id, text: $text, citation: $citation, attribution: $attribution, layout: $layout, picture: $picture, video: $video, names: $names, design: $design, points: $points)';
}


}

/// @nodoc
abstract mixin class _$FragmentCopyWith<$Res> implements $FragmentCopyWith<$Res> {
  factory _$FragmentCopyWith(_Fragment value, $Res Function(_Fragment) _then) = __$FragmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, String? citation, String? attribution, FragmentLayout layout, Picture? picture, String? video, List<String> names, CardDesign design, PointsSlide? points
});


@override $PictureCopyWith<$Res>? get picture;@override $PointsSlideCopyWith<$Res>? get points;

}
/// @nodoc
class __$FragmentCopyWithImpl<$Res>
    implements _$FragmentCopyWith<$Res> {
  __$FragmentCopyWithImpl(this._self, this._then);

  final _Fragment _self;
  final $Res Function(_Fragment) _then;

/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? citation = freezed,Object? attribution = freezed,Object? layout = null,Object? picture = freezed,Object? video = freezed,Object? names = null,Object? design = null,Object? points = freezed,}) {
  return _then(_Fragment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,citation: freezed == citation ? _self.citation : citation // ignore: cast_nullable_to_non_nullable
as String?,attribution: freezed == attribution ? _self.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String?,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as FragmentLayout,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as Picture?,video: freezed == video ? _self.video : video // ignore: cast_nullable_to_non_nullable
as String?,names: null == names ? _self._names : names // ignore: cast_nullable_to_non_nullable
as List<String>,design: null == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as CardDesign,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as PointsSlide?,
  ));
}

/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PictureCopyWith<$Res>? get picture {
    if (_self.picture == null) {
    return null;
  }

  return $PictureCopyWith<$Res>(_self.picture!, (value) {
    return _then(_self.copyWith(picture: value));
  });
}/// Create a copy of Fragment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PointsSlideCopyWith<$Res>? get points {
    if (_self.points == null) {
    return null;
  }

  return $PointsSlideCopyWith<$Res>(_self.points!, (value) {
    return _then(_self.copyWith(points: value));
  });
}
}

// dart format on
