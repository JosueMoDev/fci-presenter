// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'projection_command.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProjectionCommand {

 CommandOrigin get origin;
/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectionCommandCopyWith<ProjectionCommand> get copyWith => _$ProjectionCommandCopyWithImpl<ProjectionCommand>(this as ProjectionCommand, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProjectionCommand;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectionCommand&&(identical(other.origin, _this.origin) || other.origin == _this.origin));
}


@override
int get hashCode {
  final _this = this as ProjectionCommand;
  return Object.hash(runtimeType,_this.origin);
}

@override
String toString() {
  final _this = this as ProjectionCommand;
  return 'ProjectionCommand(origin: ${_this.origin})';
}


}

/// @nodoc
abstract mixin class $ProjectionCommandCopyWith<$Res>  {
  factory $ProjectionCommandCopyWith(ProjectionCommand value, $Res Function(ProjectionCommand) _then) = _$ProjectionCommandCopyWithImpl;
@useResult
$Res call({
 CommandOrigin origin
});




}
/// @nodoc
class _$ProjectionCommandCopyWithImpl<$Res>
    implements $ProjectionCommandCopyWith<$Res> {
  _$ProjectionCommandCopyWithImpl(this._self, this._then);

  final ProjectionCommand _self;
  final $Res Function(ProjectionCommand) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? origin = null,}) {
  return _then(_self.copyWith(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectionCommand].
extension ProjectionCommandPatterns on ProjectionCommand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Project value)?  project,TResult Function( Replace value)?  replace,TResult Function( Next value)?  next,TResult Function( Previous value)?  previous,TResult Function( SetMode value)?  setMode,TResult Function( Clear value)?  clear,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Project() when project != null:
return project(_that);case Replace() when replace != null:
return replace(_that);case Next() when next != null:
return next(_that);case Previous() when previous != null:
return previous(_that);case SetMode() when setMode != null:
return setMode(_that);case Clear() when clear != null:
return clear(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Project value)  project,required TResult Function( Replace value)  replace,required TResult Function( Next value)  next,required TResult Function( Previous value)  previous,required TResult Function( SetMode value)  setMode,required TResult Function( Clear value)  clear,}){
final _that = this;
switch (_that) {
case Project():
return project(_that);case Replace():
return replace(_that);case Next():
return next(_that);case Previous():
return previous(_that);case SetMode():
return setMode(_that);case Clear():
return clear(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Project value)?  project,TResult? Function( Replace value)?  replace,TResult? Function( Next value)?  next,TResult? Function( Previous value)?  previous,TResult? Function( SetMode value)?  setMode,TResult? Function( Clear value)?  clear,}){
final _that = this;
switch (_that) {
case Project() when project != null:
return project(_that);case Replace() when replace != null:
return replace(_that);case Next() when next != null:
return next(_that);case Previous() when previous != null:
return previous(_that);case SetMode() when setMode != null:
return setMode(_that);case Clear() when clear != null:
return clear(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ProjectableContent content,  String fragmentId,  CommandOrigin origin)?  project,TResult Function( ProjectableContent content,  String fragmentId,  CommandOrigin origin)?  replace,TResult Function( CommandOrigin origin)?  next,TResult Function( CommandOrigin origin)?  previous,TResult Function( ProjectionMode mode,  CommandOrigin origin)?  setMode,TResult Function( CommandOrigin origin)?  clear,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Project() when project != null:
return project(_that.content,_that.fragmentId,_that.origin);case Replace() when replace != null:
return replace(_that.content,_that.fragmentId,_that.origin);case Next() when next != null:
return next(_that.origin);case Previous() when previous != null:
return previous(_that.origin);case SetMode() when setMode != null:
return setMode(_that.mode,_that.origin);case Clear() when clear != null:
return clear(_that.origin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ProjectableContent content,  String fragmentId,  CommandOrigin origin)  project,required TResult Function( ProjectableContent content,  String fragmentId,  CommandOrigin origin)  replace,required TResult Function( CommandOrigin origin)  next,required TResult Function( CommandOrigin origin)  previous,required TResult Function( ProjectionMode mode,  CommandOrigin origin)  setMode,required TResult Function( CommandOrigin origin)  clear,}) {final _that = this;
switch (_that) {
case Project():
return project(_that.content,_that.fragmentId,_that.origin);case Replace():
return replace(_that.content,_that.fragmentId,_that.origin);case Next():
return next(_that.origin);case Previous():
return previous(_that.origin);case SetMode():
return setMode(_that.mode,_that.origin);case Clear():
return clear(_that.origin);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ProjectableContent content,  String fragmentId,  CommandOrigin origin)?  project,TResult? Function( ProjectableContent content,  String fragmentId,  CommandOrigin origin)?  replace,TResult? Function( CommandOrigin origin)?  next,TResult? Function( CommandOrigin origin)?  previous,TResult? Function( ProjectionMode mode,  CommandOrigin origin)?  setMode,TResult? Function( CommandOrigin origin)?  clear,}) {final _that = this;
switch (_that) {
case Project() when project != null:
return project(_that.content,_that.fragmentId,_that.origin);case Replace() when replace != null:
return replace(_that.content,_that.fragmentId,_that.origin);case Next() when next != null:
return next(_that.origin);case Previous() when previous != null:
return previous(_that.origin);case SetMode() when setMode != null:
return setMode(_that.mode,_that.origin);case Clear() when clear != null:
return clear(_that.origin);case _:
  return null;

}
}

}

/// @nodoc


class Project implements ProjectionCommand {
  const Project({required this.content, required this.fragmentId, this.origin = CommandOrigin.operator});
  

 final  ProjectableContent content;
 final  String fragmentId;
@override@JsonKey() final  CommandOrigin origin;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectCopyWith<Project> get copyWith => _$ProjectCopyWithImpl<Project>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Project&&(identical(other.content, content) || other.content == content)&&(identical(other.fragmentId, fragmentId) || other.fragmentId == fragmentId)&&(identical(other.origin, origin) || other.origin == origin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,content,fragmentId,origin);
}

@override
String toString() {
    return 'ProjectionCommand.project(content: $content, fragmentId: $fragmentId, origin: $origin)';
}


}

/// @nodoc
abstract mixin class $ProjectCopyWith<$Res> implements $ProjectionCommandCopyWith<$Res> {
  factory $ProjectCopyWith(Project value, $Res Function(Project) _then) = _$ProjectCopyWithImpl;
@override @useResult
$Res call({
 ProjectableContent content, String fragmentId, CommandOrigin origin
});


$ProjectableContentCopyWith<$Res> get content;

}
/// @nodoc
class _$ProjectCopyWithImpl<$Res>
    implements $ProjectCopyWith<$Res> {
  _$ProjectCopyWithImpl(this._self, this._then);

  final Project _self;
  final $Res Function(Project) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = null,Object? fragmentId = null,Object? origin = null,}) {
  return _then(Project(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as ProjectableContent,fragmentId: null == fragmentId ? _self.fragmentId : fragmentId // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectableContentCopyWith<$Res> get content {
  
  return $ProjectableContentCopyWith<$Res>(_self.content, (value) {
    return _then(_self.copyWith(content: value));
  });
}
}

/// @nodoc


class Replace implements ProjectionCommand {
  const Replace({required this.content, required this.fragmentId, this.origin = CommandOrigin.operator});
  

 final  ProjectableContent content;
 final  String fragmentId;
@override@JsonKey() final  CommandOrigin origin;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplaceCopyWith<Replace> get copyWith => _$ReplaceCopyWithImpl<Replace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Replace&&(identical(other.content, content) || other.content == content)&&(identical(other.fragmentId, fragmentId) || other.fragmentId == fragmentId)&&(identical(other.origin, origin) || other.origin == origin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,content,fragmentId,origin);
}

@override
String toString() {
    return 'ProjectionCommand.replace(content: $content, fragmentId: $fragmentId, origin: $origin)';
}


}

/// @nodoc
abstract mixin class $ReplaceCopyWith<$Res> implements $ProjectionCommandCopyWith<$Res> {
  factory $ReplaceCopyWith(Replace value, $Res Function(Replace) _then) = _$ReplaceCopyWithImpl;
@override @useResult
$Res call({
 ProjectableContent content, String fragmentId, CommandOrigin origin
});


$ProjectableContentCopyWith<$Res> get content;

}
/// @nodoc
class _$ReplaceCopyWithImpl<$Res>
    implements $ReplaceCopyWith<$Res> {
  _$ReplaceCopyWithImpl(this._self, this._then);

  final Replace _self;
  final $Res Function(Replace) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = null,Object? fragmentId = null,Object? origin = null,}) {
  return _then(Replace(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as ProjectableContent,fragmentId: null == fragmentId ? _self.fragmentId : fragmentId // ignore: cast_nullable_to_non_nullable
as String,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectableContentCopyWith<$Res> get content {
  
  return $ProjectableContentCopyWith<$Res>(_self.content, (value) {
    return _then(_self.copyWith(content: value));
  });
}
}

/// @nodoc


class Next implements ProjectionCommand {
  const Next({this.origin = CommandOrigin.operator});
  

@override@JsonKey() final  CommandOrigin origin;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NextCopyWith<Next> get copyWith => _$NextCopyWithImpl<Next>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Next&&(identical(other.origin, origin) || other.origin == origin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,origin);
}

@override
String toString() {
    return 'ProjectionCommand.next(origin: $origin)';
}


}

/// @nodoc
abstract mixin class $NextCopyWith<$Res> implements $ProjectionCommandCopyWith<$Res> {
  factory $NextCopyWith(Next value, $Res Function(Next) _then) = _$NextCopyWithImpl;
@override @useResult
$Res call({
 CommandOrigin origin
});




}
/// @nodoc
class _$NextCopyWithImpl<$Res>
    implements $NextCopyWith<$Res> {
  _$NextCopyWithImpl(this._self, this._then);

  final Next _self;
  final $Res Function(Next) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,}) {
  return _then(Next(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}


}

/// @nodoc


class Previous implements ProjectionCommand {
  const Previous({this.origin = CommandOrigin.operator});
  

@override@JsonKey() final  CommandOrigin origin;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviousCopyWith<Previous> get copyWith => _$PreviousCopyWithImpl<Previous>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Previous&&(identical(other.origin, origin) || other.origin == origin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,origin);
}

@override
String toString() {
    return 'ProjectionCommand.previous(origin: $origin)';
}


}

/// @nodoc
abstract mixin class $PreviousCopyWith<$Res> implements $ProjectionCommandCopyWith<$Res> {
  factory $PreviousCopyWith(Previous value, $Res Function(Previous) _then) = _$PreviousCopyWithImpl;
@override @useResult
$Res call({
 CommandOrigin origin
});




}
/// @nodoc
class _$PreviousCopyWithImpl<$Res>
    implements $PreviousCopyWith<$Res> {
  _$PreviousCopyWithImpl(this._self, this._then);

  final Previous _self;
  final $Res Function(Previous) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,}) {
  return _then(Previous(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}


}

/// @nodoc


class SetMode implements ProjectionCommand {
  const SetMode(this.mode, {this.origin = CommandOrigin.operator});
  

 final  ProjectionMode mode;
@override@JsonKey() final  CommandOrigin origin;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetModeCopyWith<SetMode> get copyWith => _$SetModeCopyWithImpl<SetMode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SetMode&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.origin, origin) || other.origin == origin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,origin);
}

@override
String toString() {
    return 'ProjectionCommand.setMode(mode: $mode, origin: $origin)';
}


}

/// @nodoc
abstract mixin class $SetModeCopyWith<$Res> implements $ProjectionCommandCopyWith<$Res> {
  factory $SetModeCopyWith(SetMode value, $Res Function(SetMode) _then) = _$SetModeCopyWithImpl;
@override @useResult
$Res call({
 ProjectionMode mode, CommandOrigin origin
});




}
/// @nodoc
class _$SetModeCopyWithImpl<$Res>
    implements $SetModeCopyWith<$Res> {
  _$SetModeCopyWithImpl(this._self, this._then);

  final SetMode _self;
  final $Res Function(SetMode) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? origin = null,}) {
  return _then(SetMode(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ProjectionMode,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}


}

/// @nodoc


class Clear implements ProjectionCommand {
  const Clear({this.origin = CommandOrigin.operator});
  

@override@JsonKey() final  CommandOrigin origin;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClearCopyWith<Clear> get copyWith => _$ClearCopyWithImpl<Clear>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Clear&&(identical(other.origin, origin) || other.origin == origin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,origin);
}

@override
String toString() {
    return 'ProjectionCommand.clear(origin: $origin)';
}


}

/// @nodoc
abstract mixin class $ClearCopyWith<$Res> implements $ProjectionCommandCopyWith<$Res> {
  factory $ClearCopyWith(Clear value, $Res Function(Clear) _then) = _$ClearCopyWithImpl;
@override @useResult
$Res call({
 CommandOrigin origin
});




}
/// @nodoc
class _$ClearCopyWithImpl<$Res>
    implements $ClearCopyWith<$Res> {
  _$ClearCopyWithImpl(this._self, this._then);

  final Clear _self;
  final $Res Function(Clear) _then;

/// Create a copy of ProjectionCommand
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,}) {
  return _then(Clear(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as CommandOrigin,
  ));
}


}

// dart format on
