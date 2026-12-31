// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'added_files.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RejectedFile {

 String get name; FileFailure get reason;
/// Create a copy of RejectedFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RejectedFileCopyWith<RejectedFile> get copyWith => _$RejectedFileCopyWithImpl<RejectedFile>(this as RejectedFile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RejectedFile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RejectedFile&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as RejectedFile;
  return Object.hash(runtimeType,_this.name,_this.reason);
}

@override
String toString() {
  final _this = this as RejectedFile;
  return 'RejectedFile(name: ${_this.name}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $RejectedFileCopyWith<$Res>  {
  factory $RejectedFileCopyWith(RejectedFile value, $Res Function(RejectedFile) _then) = _$RejectedFileCopyWithImpl;
@useResult
$Res call({
 String name, FileFailure reason
});




}
/// @nodoc
class _$RejectedFileCopyWithImpl<$Res>
    implements $RejectedFileCopyWith<$Res> {
  _$RejectedFileCopyWithImpl(this._self, this._then);

  final RejectedFile _self;
  final $Res Function(RejectedFile) _then;

/// Create a copy of RejectedFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? reason = null,}) {
  return _then(RejectedFile(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as FileFailure,
  ));
}

}


/// Adds pattern-matching-related methods to [RejectedFile].
extension RejectedFilePatterns on RejectedFile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RejectedFile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RejectedFile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RejectedFile value)  $default,){
final _that = this;
switch (_that) {
case _RejectedFile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RejectedFile value)?  $default,){
final _that = this;
switch (_that) {
case _RejectedFile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  FileFailure reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RejectedFile() when $default != null:
return $default(_that.name,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  FileFailure reason)  $default,) {final _that = this;
switch (_that) {
case _RejectedFile():
return $default(_that.name,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  FileFailure reason)?  $default,) {final _that = this;
switch (_that) {
case _RejectedFile() when $default != null:
return $default(_that.name,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _RejectedFile implements RejectedFile {
  const _RejectedFile({required this.name, required this.reason});
  

@override final  String name;
@override final  FileFailure reason;

/// Create a copy of RejectedFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RejectedFileCopyWith<_RejectedFile> get copyWith => __$RejectedFileCopyWithImpl<_RejectedFile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RejectedFile&&(identical(other.name, name) || other.name == name)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,reason);
}

@override
String toString() {
    return 'RejectedFile(name: $name, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$RejectedFileCopyWith<$Res> implements $RejectedFileCopyWith<$Res> {
  factory _$RejectedFileCopyWith(_RejectedFile value, $Res Function(_RejectedFile) _then) = __$RejectedFileCopyWithImpl;
@override @useResult
$Res call({
 String name, FileFailure reason
});




}
/// @nodoc
class __$RejectedFileCopyWithImpl<$Res>
    implements _$RejectedFileCopyWith<$Res> {
  __$RejectedFileCopyWithImpl(this._self, this._then);

  final _RejectedFile _self;
  final $Res Function(_RejectedFile) _then;

/// Create a copy of RejectedFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? reason = null,}) {
  return _then(_RejectedFile(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as FileFailure,
  ));
}


}

/// @nodoc
mixin _$AddedFiles {

 List<ProjectableContent> get contents; List<RejectedFile> get rejected;
/// Create a copy of AddedFiles
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddedFilesCopyWith<AddedFiles> get copyWith => _$AddedFilesCopyWithImpl<AddedFiles>(this as AddedFiles, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AddedFiles;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddedFiles&&const DeepCollectionEquality().equals(other.contents, _this.contents)&&const DeepCollectionEquality().equals(other.rejected, _this.rejected));
}


@override
int get hashCode {
  final _this = this as AddedFiles;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.contents),const DeepCollectionEquality().hash(_this.rejected));
}

@override
String toString() {
  final _this = this as AddedFiles;
  return 'AddedFiles(contents: ${_this.contents}, rejected: ${_this.rejected})';
}


}

/// @nodoc
abstract mixin class $AddedFilesCopyWith<$Res>  {
  factory $AddedFilesCopyWith(AddedFiles value, $Res Function(AddedFiles) _then) = _$AddedFilesCopyWithImpl;
@useResult
$Res call({
 List<ProjectableContent> contents, List<RejectedFile> rejected
});




}
/// @nodoc
class _$AddedFilesCopyWithImpl<$Res>
    implements $AddedFilesCopyWith<$Res> {
  _$AddedFilesCopyWithImpl(this._self, this._then);

  final AddedFiles _self;
  final $Res Function(AddedFiles) _then;

/// Create a copy of AddedFiles
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contents = null,Object? rejected = null,}) {
  return _then(AddedFiles(
contents: null == contents ? _self.contents : contents // ignore: cast_nullable_to_non_nullable
as List<ProjectableContent>,rejected: null == rejected ? _self.rejected : rejected // ignore: cast_nullable_to_non_nullable
as List<RejectedFile>,
  ));
}

}


/// Adds pattern-matching-related methods to [AddedFiles].
extension AddedFilesPatterns on AddedFiles {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddedFiles value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddedFiles() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddedFiles value)  $default,){
final _that = this;
switch (_that) {
case _AddedFiles():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddedFiles value)?  $default,){
final _that = this;
switch (_that) {
case _AddedFiles() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProjectableContent> contents,  List<RejectedFile> rejected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddedFiles() when $default != null:
return $default(_that.contents,_that.rejected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProjectableContent> contents,  List<RejectedFile> rejected)  $default,) {final _that = this;
switch (_that) {
case _AddedFiles():
return $default(_that.contents,_that.rejected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProjectableContent> contents,  List<RejectedFile> rejected)?  $default,) {final _that = this;
switch (_that) {
case _AddedFiles() when $default != null:
return $default(_that.contents,_that.rejected);case _:
  return null;

}
}

}

/// @nodoc


class _AddedFiles implements AddedFiles {
  const _AddedFiles({ List<ProjectableContent> contents = const <ProjectableContent>[],  List<RejectedFile> rejected = const <RejectedFile>[]}): _contents = contents,_rejected = rejected;
  

 final  List<ProjectableContent> _contents;
@override@JsonKey() List<ProjectableContent> get contents {
  if (_contents is EqualUnmodifiableListView) return _contents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contents);
}

 final  List<RejectedFile> _rejected;
@override@JsonKey() List<RejectedFile> get rejected {
  if (_rejected is EqualUnmodifiableListView) return _rejected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rejected);
}


/// Create a copy of AddedFiles
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddedFilesCopyWith<_AddedFiles> get copyWith => __$AddedFilesCopyWithImpl<_AddedFiles>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddedFiles&&const DeepCollectionEquality().equals(other.contents, _contents)&&const DeepCollectionEquality().equals(other.rejected, _rejected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_contents),const DeepCollectionEquality().hash(_rejected));
}

@override
String toString() {
    return 'AddedFiles(contents: $contents, rejected: $rejected)';
}


}

/// @nodoc
abstract mixin class _$AddedFilesCopyWith<$Res> implements $AddedFilesCopyWith<$Res> {
  factory _$AddedFilesCopyWith(_AddedFiles value, $Res Function(_AddedFiles) _then) = __$AddedFilesCopyWithImpl;
@override @useResult
$Res call({
 List<ProjectableContent> contents, List<RejectedFile> rejected
});




}
/// @nodoc
class __$AddedFilesCopyWithImpl<$Res>
    implements _$AddedFilesCopyWith<$Res> {
  __$AddedFilesCopyWithImpl(this._self, this._then);

  final _AddedFiles _self;
  final $Res Function(_AddedFiles) _then;

/// Create a copy of AddedFiles
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? contents = null,Object? rejected = null,}) {
  return _then(_AddedFiles(
contents: null == contents ? _self._contents : contents // ignore: cast_nullable_to_non_nullable
as List<ProjectableContent>,rejected: null == rejected ? _self._rejected : rejected // ignore: cast_nullable_to_non_nullable
as List<RejectedFile>,
  ));
}


}

// dart format on
