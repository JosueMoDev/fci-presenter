// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'song_background.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SongBackground {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SongBackground);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SongBackground()';
}


}

/// @nodoc
class $SongBackgroundCopyWith<$Res>  {
$SongBackgroundCopyWith(SongBackground _, $Res Function(SongBackground) __);
}


/// Adds pattern-matching-related methods to [SongBackground].
extension SongBackgroundPatterns on SongBackground {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SongMotion value)?  motion,TResult Function( SongImages value)?  images,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SongMotion() when motion != null:
return motion(_that);case SongImages() when images != null:
return images(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SongMotion value)  motion,required TResult Function( SongImages value)  images,}){
final _that = this;
switch (_that) {
case SongMotion():
return motion(_that);case SongImages():
return images(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SongMotion value)?  motion,TResult? Function( SongImages value)?  images,}){
final _that = this;
switch (_that) {
case SongMotion() when motion != null:
return motion(_that);case SongImages() when images != null:
return images(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( MotionBackground motion,  BackgroundGroup? behind)?  motion,TResult Function( BackgroundGroup group)?  images,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SongMotion() when motion != null:
return motion(_that.motion,_that.behind);case SongImages() when images != null:
return images(_that.group);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( MotionBackground motion,  BackgroundGroup? behind)  motion,required TResult Function( BackgroundGroup group)  images,}) {final _that = this;
switch (_that) {
case SongMotion():
return motion(_that.motion,_that.behind);case SongImages():
return images(_that.group);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( MotionBackground motion,  BackgroundGroup? behind)?  motion,TResult? Function( BackgroundGroup group)?  images,}) {final _that = this;
switch (_that) {
case SongMotion() when motion != null:
return motion(_that.motion,_that.behind);case SongImages() when images != null:
return images(_that.group);case _:
  return null;

}
}

}

/// @nodoc


class SongMotion extends SongBackground {
  const SongMotion(this.motion, {this.behind}): super._();
  

 final  MotionBackground motion;
 final  BackgroundGroup? behind;

/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongMotionCopyWith<SongMotion> get copyWith => _$SongMotionCopyWithImpl<SongMotion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SongMotion&&(identical(other.motion, motion) || other.motion == motion)&&(identical(other.behind, behind) || other.behind == behind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,motion,behind);
}

@override
String toString() {
    return 'SongBackground.motion(motion: $motion, behind: $behind)';
}


}

/// @nodoc
abstract mixin class $SongMotionCopyWith<$Res> implements $SongBackgroundCopyWith<$Res> {
  factory $SongMotionCopyWith(SongMotion value, $Res Function(SongMotion) _then) = _$SongMotionCopyWithImpl;
@useResult
$Res call({
 MotionBackground motion, BackgroundGroup? behind
});


$MotionBackgroundCopyWith<$Res> get motion;$BackgroundGroupCopyWith<$Res>? get behind;

}
/// @nodoc
class _$SongMotionCopyWithImpl<$Res>
    implements $SongMotionCopyWith<$Res> {
  _$SongMotionCopyWithImpl(this._self, this._then);

  final SongMotion _self;
  final $Res Function(SongMotion) _then;

/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? motion = null,Object? behind = freezed,}) {
  return _then(SongMotion(
null == motion ? _self.motion : motion // ignore: cast_nullable_to_non_nullable
as MotionBackground,behind: freezed == behind ? _self.behind : behind // ignore: cast_nullable_to_non_nullable
as BackgroundGroup?,
  ));
}

/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MotionBackgroundCopyWith<$Res> get motion {
  
  return $MotionBackgroundCopyWith<$Res>(_self.motion, (value) {
    return _then(_self.copyWith(motion: value));
  });
}/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackgroundGroupCopyWith<$Res>? get behind {
    if (_self.behind == null) {
    return null;
  }

  return $BackgroundGroupCopyWith<$Res>(_self.behind!, (value) {
    return _then(_self.copyWith(behind: value));
  });
}
}

/// @nodoc


class SongImages extends SongBackground {
  const SongImages(this.group): super._();
  

 final  BackgroundGroup group;

/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongImagesCopyWith<SongImages> get copyWith => _$SongImagesCopyWithImpl<SongImages>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SongImages&&(identical(other.group, group) || other.group == group));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group);
}

@override
String toString() {
    return 'SongBackground.images(group: $group)';
}


}

/// @nodoc
abstract mixin class $SongImagesCopyWith<$Res> implements $SongBackgroundCopyWith<$Res> {
  factory $SongImagesCopyWith(SongImages value, $Res Function(SongImages) _then) = _$SongImagesCopyWithImpl;
@useResult
$Res call({
 BackgroundGroup group
});


$BackgroundGroupCopyWith<$Res> get group;

}
/// @nodoc
class _$SongImagesCopyWithImpl<$Res>
    implements $SongImagesCopyWith<$Res> {
  _$SongImagesCopyWithImpl(this._self, this._then);

  final SongImages _self;
  final $Res Function(SongImages) _then;

/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? group = null,}) {
  return _then(SongImages(
null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as BackgroundGroup,
  ));
}

/// Create a copy of SongBackground
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackgroundGroupCopyWith<$Res> get group {
  
  return $BackgroundGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}

// dart format on
