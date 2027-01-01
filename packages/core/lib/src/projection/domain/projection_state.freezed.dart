// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'projection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProjectionState {

 ProjectableContent? get liveContent; Fragment? get liveFragment; ProjectionMode get mode;
/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectionStateCopyWith<ProjectionState> get copyWith => _$ProjectionStateCopyWithImpl<ProjectionState>(this as ProjectionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProjectionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectionState&&(identical(other.liveContent, _this.liveContent) || other.liveContent == _this.liveContent)&&(identical(other.liveFragment, _this.liveFragment) || other.liveFragment == _this.liveFragment)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as ProjectionState;
  return Object.hash(runtimeType,_this.liveContent,_this.liveFragment,_this.mode);
}

@override
String toString() {
  final _this = this as ProjectionState;
  return 'ProjectionState(liveContent: ${_this.liveContent}, liveFragment: ${_this.liveFragment}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $ProjectionStateCopyWith<$Res>  {
  factory $ProjectionStateCopyWith(ProjectionState value, $Res Function(ProjectionState) _then) = _$ProjectionStateCopyWithImpl;
@useResult
$Res call({
 ProjectableContent? liveContent, Fragment? liveFragment, ProjectionMode mode
});


$ProjectableContentCopyWith<$Res>? get liveContent;$FragmentCopyWith<$Res>? get liveFragment;

}
/// @nodoc
class _$ProjectionStateCopyWithImpl<$Res>
    implements $ProjectionStateCopyWith<$Res> {
  _$ProjectionStateCopyWithImpl(this._self, this._then);

  final ProjectionState _self;
  final $Res Function(ProjectionState) _then;

/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? liveContent = freezed,Object? liveFragment = freezed,Object? mode = null,}) {
  return _then(ProjectionState(
liveContent: freezed == liveContent ? _self.liveContent : liveContent // ignore: cast_nullable_to_non_nullable
as ProjectableContent?,liveFragment: freezed == liveFragment ? _self.liveFragment : liveFragment // ignore: cast_nullable_to_non_nullable
as Fragment?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ProjectionMode,
  ));
}
/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectableContentCopyWith<$Res>? get liveContent {
    if (_self.liveContent == null) {
    return null;
  }

  return $ProjectableContentCopyWith<$Res>(_self.liveContent!, (value) {
    return _then(_self.copyWith(liveContent: value));
  });
}/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FragmentCopyWith<$Res>? get liveFragment {
    if (_self.liveFragment == null) {
    return null;
  }

  return $FragmentCopyWith<$Res>(_self.liveFragment!, (value) {
    return _then(_self.copyWith(liveFragment: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProjectionState].
extension ProjectionStatePatterns on ProjectionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectionState value)  $default,){
final _that = this;
switch (_that) {
case _ProjectionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectionState value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProjectableContent? liveContent,  Fragment? liveFragment,  ProjectionMode mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectionState() when $default != null:
return $default(_that.liveContent,_that.liveFragment,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProjectableContent? liveContent,  Fragment? liveFragment,  ProjectionMode mode)  $default,) {final _that = this;
switch (_that) {
case _ProjectionState():
return $default(_that.liveContent,_that.liveFragment,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProjectableContent? liveContent,  Fragment? liveFragment,  ProjectionMode mode)?  $default,) {final _that = this;
switch (_that) {
case _ProjectionState() when $default != null:
return $default(_that.liveContent,_that.liveFragment,_that.mode);case _:
  return null;

}
}

}

/// @nodoc


class _ProjectionState extends ProjectionState {
  const _ProjectionState({this.liveContent, this.liveFragment, this.mode = ProjectionMode.normal}): super._();
  

@override final  ProjectableContent? liveContent;
@override final  Fragment? liveFragment;
@override@JsonKey() final  ProjectionMode mode;

/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectionStateCopyWith<_ProjectionState> get copyWith => __$ProjectionStateCopyWithImpl<_ProjectionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectionState&&(identical(other.liveContent, liveContent) || other.liveContent == liveContent)&&(identical(other.liveFragment, liveFragment) || other.liveFragment == liveFragment)&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,liveContent,liveFragment,mode);
}

@override
String toString() {
    return 'ProjectionState(liveContent: $liveContent, liveFragment: $liveFragment, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$ProjectionStateCopyWith<$Res> implements $ProjectionStateCopyWith<$Res> {
  factory _$ProjectionStateCopyWith(_ProjectionState value, $Res Function(_ProjectionState) _then) = __$ProjectionStateCopyWithImpl;
@override @useResult
$Res call({
 ProjectableContent? liveContent, Fragment? liveFragment, ProjectionMode mode
});


@override $ProjectableContentCopyWith<$Res>? get liveContent;@override $FragmentCopyWith<$Res>? get liveFragment;

}
/// @nodoc
class __$ProjectionStateCopyWithImpl<$Res>
    implements _$ProjectionStateCopyWith<$Res> {
  __$ProjectionStateCopyWithImpl(this._self, this._then);

  final _ProjectionState _self;
  final $Res Function(_ProjectionState) _then;

/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? liveContent = freezed,Object? liveFragment = freezed,Object? mode = null,}) {
  return _then(_ProjectionState(
liveContent: freezed == liveContent ? _self.liveContent : liveContent // ignore: cast_nullable_to_non_nullable
as ProjectableContent?,liveFragment: freezed == liveFragment ? _self.liveFragment : liveFragment // ignore: cast_nullable_to_non_nullable
as Fragment?,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ProjectionMode,
  ));
}

/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectableContentCopyWith<$Res>? get liveContent {
    if (_self.liveContent == null) {
    return null;
  }

  return $ProjectableContentCopyWith<$Res>(_self.liveContent!, (value) {
    return _then(_self.copyWith(liveContent: value));
  });
}/// Create a copy of ProjectionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FragmentCopyWith<$Res>? get liveFragment {
    if (_self.liveFragment == null) {
    return null;
  }

  return $FragmentCopyWith<$Res>(_self.liveFragment!, (value) {
    return _then(_self.copyWith(liveFragment: value));
  });
}
}

// dart format on
