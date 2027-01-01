// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Session {

 ProjectionState get projection; String get background; BackgroundGroup? get backgroundGroup;
/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionCopyWith<Session> get copyWith => _$SessionCopyWithImpl<Session>(this as Session, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Session;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Session&&(identical(other.projection, _this.projection) || other.projection == _this.projection)&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.backgroundGroup, _this.backgroundGroup) || other.backgroundGroup == _this.backgroundGroup));
}


@override
int get hashCode {
  final _this = this as Session;
  return Object.hash(runtimeType,_this.projection,_this.background,_this.backgroundGroup);
}

@override
String toString() {
  final _this = this as Session;
  return 'Session(projection: ${_this.projection}, background: ${_this.background}, backgroundGroup: ${_this.backgroundGroup})';
}


}

/// @nodoc
abstract mixin class $SessionCopyWith<$Res>  {
  factory $SessionCopyWith(Session value, $Res Function(Session) _then) = _$SessionCopyWithImpl;
@useResult
$Res call({
 ProjectionState projection, String background, BackgroundGroup? backgroundGroup
});


$ProjectionStateCopyWith<$Res> get projection;$BackgroundGroupCopyWith<$Res>? get backgroundGroup;

}
/// @nodoc
class _$SessionCopyWithImpl<$Res>
    implements $SessionCopyWith<$Res> {
  _$SessionCopyWithImpl(this._self, this._then);

  final Session _self;
  final $Res Function(Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? projection = null,Object? background = null,Object? backgroundGroup = freezed,}) {
  return _then(Session(
projection: null == projection ? _self.projection : projection // ignore: cast_nullable_to_non_nullable
as ProjectionState,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as String,backgroundGroup: freezed == backgroundGroup ? _self.backgroundGroup : backgroundGroup // ignore: cast_nullable_to_non_nullable
as BackgroundGroup?,
  ));
}
/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectionStateCopyWith<$Res> get projection {
  
  return $ProjectionStateCopyWith<$Res>(_self.projection, (value) {
    return _then(_self.copyWith(projection: value));
  });
}/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackgroundGroupCopyWith<$Res>? get backgroundGroup {
    if (_self.backgroundGroup == null) {
    return null;
  }

  return $BackgroundGroupCopyWith<$Res>(_self.backgroundGroup!, (value) {
    return _then(_self.copyWith(backgroundGroup: value));
  });
}
}


/// Adds pattern-matching-related methods to [Session].
extension SessionPatterns on Session {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Session value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Session value)  $default,){
final _that = this;
switch (_that) {
case _Session():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Session value)?  $default,){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProjectionState projection,  String background,  BackgroundGroup? backgroundGroup)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.projection,_that.background,_that.backgroundGroup);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProjectionState projection,  String background,  BackgroundGroup? backgroundGroup)  $default,) {final _that = this;
switch (_that) {
case _Session():
return $default(_that.projection,_that.background,_that.backgroundGroup);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProjectionState projection,  String background,  BackgroundGroup? backgroundGroup)?  $default,) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.projection,_that.background,_that.backgroundGroup);case _:
  return null;

}
}

}

/// @nodoc


class _Session extends Session {
  const _Session({required this.projection, required this.background, this.backgroundGroup}): super._();
  

@override final  ProjectionState projection;
@override final  String background;
@override final  BackgroundGroup? backgroundGroup;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionCopyWith<_Session> get copyWith => __$SessionCopyWithImpl<_Session>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Session&&(identical(other.projection, projection) || other.projection == projection)&&(identical(other.background, background) || other.background == background)&&(identical(other.backgroundGroup, backgroundGroup) || other.backgroundGroup == backgroundGroup));
}


@override
int get hashCode {
    return Object.hash(runtimeType,projection,background,backgroundGroup);
}

@override
String toString() {
    return 'Session(projection: $projection, background: $background, backgroundGroup: $backgroundGroup)';
}


}

/// @nodoc
abstract mixin class _$SessionCopyWith<$Res> implements $SessionCopyWith<$Res> {
  factory _$SessionCopyWith(_Session value, $Res Function(_Session) _then) = __$SessionCopyWithImpl;
@override @useResult
$Res call({
 ProjectionState projection, String background, BackgroundGroup? backgroundGroup
});


@override $ProjectionStateCopyWith<$Res> get projection;@override $BackgroundGroupCopyWith<$Res>? get backgroundGroup;

}
/// @nodoc
class __$SessionCopyWithImpl<$Res>
    implements _$SessionCopyWith<$Res> {
  __$SessionCopyWithImpl(this._self, this._then);

  final _Session _self;
  final $Res Function(_Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? projection = null,Object? background = null,Object? backgroundGroup = freezed,}) {
  return _then(_Session(
projection: null == projection ? _self.projection : projection // ignore: cast_nullable_to_non_nullable
as ProjectionState,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as String,backgroundGroup: freezed == backgroundGroup ? _self.backgroundGroup : backgroundGroup // ignore: cast_nullable_to_non_nullable
as BackgroundGroup?,
  ));
}

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectionStateCopyWith<$Res> get projection {
  
  return $ProjectionStateCopyWith<$Res>(_self.projection, (value) {
    return _then(_self.copyWith(projection: value));
  });
}/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackgroundGroupCopyWith<$Res>? get backgroundGroup {
    if (_self.backgroundGroup == null) {
    return null;
  }

  return $BackgroundGroupCopyWith<$Res>(_self.backgroundGroup!, (value) {
    return _then(_self.copyWith(backgroundGroup: value));
  });
}
}

// dart format on
