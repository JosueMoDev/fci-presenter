// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'projectable_content.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProjectableContent {

 ContentOrigin get origin; String get title; List<Fragment> get fragments; OccasionAnimation? get animation; SlideInterval? get interval;
/// Create a copy of ProjectableContent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectableContentCopyWith<ProjectableContent> get copyWith => _$ProjectableContentCopyWithImpl<ProjectableContent>(this as ProjectableContent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProjectableContent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectableContent&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.fragments, _this.fragments)&&(identical(other.animation, _this.animation) || other.animation == _this.animation)&&(identical(other.interval, _this.interval) || other.interval == _this.interval));
}


@override
int get hashCode {
  final _this = this as ProjectableContent;
  return Object.hash(runtimeType,_this.origin,_this.title,const DeepCollectionEquality().hash(_this.fragments),_this.animation,_this.interval);
}

@override
String toString() {
  final _this = this as ProjectableContent;
  return 'ProjectableContent(origin: ${_this.origin}, title: ${_this.title}, fragments: ${_this.fragments}, animation: ${_this.animation}, interval: ${_this.interval})';
}


}

/// @nodoc
abstract mixin class $ProjectableContentCopyWith<$Res>  {
  factory $ProjectableContentCopyWith(ProjectableContent value, $Res Function(ProjectableContent) _then) = _$ProjectableContentCopyWithImpl;
@useResult
$Res call({
 ContentOrigin origin, String title, List<Fragment> fragments, OccasionAnimation? animation, SlideInterval? interval
});


$ContentOriginCopyWith<$Res> get origin;

}
/// @nodoc
class _$ProjectableContentCopyWithImpl<$Res>
    implements $ProjectableContentCopyWith<$Res> {
  _$ProjectableContentCopyWithImpl(this._self, this._then);

  final ProjectableContent _self;
  final $Res Function(ProjectableContent) _then;

/// Create a copy of ProjectableContent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? origin = null,Object? title = null,Object? fragments = null,Object? animation = freezed,Object? interval = freezed,}) {
  return _then(ProjectableContent(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as ContentOrigin,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,fragments: null == fragments ? _self.fragments : fragments // ignore: cast_nullable_to_non_nullable
as List<Fragment>,animation: freezed == animation ? _self.animation : animation // ignore: cast_nullable_to_non_nullable
as OccasionAnimation?,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as SlideInterval?,
  ));
}
/// Create a copy of ProjectableContent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentOriginCopyWith<$Res> get origin {
  
  return $ContentOriginCopyWith<$Res>(_self.origin, (value) {
    return _then(_self.copyWith(origin: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProjectableContent].
extension ProjectableContentPatterns on ProjectableContent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectableContent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectableContent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectableContent value)  $default,){
final _that = this;
switch (_that) {
case _ProjectableContent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectableContent value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectableContent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ContentOrigin origin,  String title,  List<Fragment> fragments,  OccasionAnimation? animation,  SlideInterval? interval)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectableContent() when $default != null:
return $default(_that.origin,_that.title,_that.fragments,_that.animation,_that.interval);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ContentOrigin origin,  String title,  List<Fragment> fragments,  OccasionAnimation? animation,  SlideInterval? interval)  $default,) {final _that = this;
switch (_that) {
case _ProjectableContent():
return $default(_that.origin,_that.title,_that.fragments,_that.animation,_that.interval);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ContentOrigin origin,  String title,  List<Fragment> fragments,  OccasionAnimation? animation,  SlideInterval? interval)?  $default,) {final _that = this;
switch (_that) {
case _ProjectableContent() when $default != null:
return $default(_that.origin,_that.title,_that.fragments,_that.animation,_that.interval);case _:
  return null;

}
}

}

/// @nodoc


class _ProjectableContent implements ProjectableContent {
  const _ProjectableContent({required this.origin, required this.title, required  List<Fragment> fragments, this.animation, this.interval}): _fragments = fragments;
  

@override final  ContentOrigin origin;
@override final  String title;
 final  List<Fragment> _fragments;
@override List<Fragment> get fragments {
  if (_fragments is EqualUnmodifiableListView) return _fragments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fragments);
}

@override final  OccasionAnimation? animation;
@override final  SlideInterval? interval;

/// Create a copy of ProjectableContent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectableContentCopyWith<_ProjectableContent> get copyWith => __$ProjectableContentCopyWithImpl<_ProjectableContent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectableContent&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.fragments, _fragments)&&(identical(other.animation, animation) || other.animation == animation)&&(identical(other.interval, interval) || other.interval == interval));
}


@override
int get hashCode {
    return Object.hash(runtimeType,origin,title,const DeepCollectionEquality().hash(_fragments),animation,interval);
}

@override
String toString() {
    return 'ProjectableContent(origin: $origin, title: $title, fragments: $fragments, animation: $animation, interval: $interval)';
}


}

/// @nodoc
abstract mixin class _$ProjectableContentCopyWith<$Res> implements $ProjectableContentCopyWith<$Res> {
  factory _$ProjectableContentCopyWith(_ProjectableContent value, $Res Function(_ProjectableContent) _then) = __$ProjectableContentCopyWithImpl;
@override @useResult
$Res call({
 ContentOrigin origin, String title, List<Fragment> fragments, OccasionAnimation? animation, SlideInterval? interval
});


@override $ContentOriginCopyWith<$Res> get origin;

}
/// @nodoc
class __$ProjectableContentCopyWithImpl<$Res>
    implements _$ProjectableContentCopyWith<$Res> {
  __$ProjectableContentCopyWithImpl(this._self, this._then);

  final _ProjectableContent _self;
  final $Res Function(_ProjectableContent) _then;

/// Create a copy of ProjectableContent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,Object? title = null,Object? fragments = null,Object? animation = freezed,Object? interval = freezed,}) {
  return _then(_ProjectableContent(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as ContentOrigin,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,fragments: null == fragments ? _self._fragments : fragments // ignore: cast_nullable_to_non_nullable
as List<Fragment>,animation: freezed == animation ? _self.animation : animation // ignore: cast_nullable_to_non_nullable
as OccasionAnimation?,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as SlideInterval?,
  ));
}

/// Create a copy of ProjectableContent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContentOriginCopyWith<$Res> get origin {
  
  return $ContentOriginCopyWith<$Res>(_self.origin, (value) {
    return _then(_self.copyWith(origin: value));
  });
}
}

// dart format on
