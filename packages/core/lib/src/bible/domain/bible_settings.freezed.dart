// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BibleSettings {

 String? get versionId;
/// Create a copy of BibleSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BibleSettingsCopyWith<BibleSettings> get copyWith => _$BibleSettingsCopyWithImpl<BibleSettings>(this as BibleSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BibleSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BibleSettings&&(identical(other.versionId, _this.versionId) || other.versionId == _this.versionId));
}


@override
int get hashCode {
  final _this = this as BibleSettings;
  return Object.hash(runtimeType,_this.versionId);
}

@override
String toString() {
  final _this = this as BibleSettings;
  return 'BibleSettings(versionId: ${_this.versionId})';
}


}

/// @nodoc
abstract mixin class $BibleSettingsCopyWith<$Res>  {
  factory $BibleSettingsCopyWith(BibleSettings value, $Res Function(BibleSettings) _then) = _$BibleSettingsCopyWithImpl;
@useResult
$Res call({
 String? versionId
});




}
/// @nodoc
class _$BibleSettingsCopyWithImpl<$Res>
    implements $BibleSettingsCopyWith<$Res> {
  _$BibleSettingsCopyWithImpl(this._self, this._then);

  final BibleSettings _self;
  final $Res Function(BibleSettings) _then;

/// Create a copy of BibleSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? versionId = freezed,}) {
  return _then(BibleSettings(
versionId: freezed == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BibleSettings].
extension BibleSettingsPatterns on BibleSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BibleSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BibleSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BibleSettings value)  $default,){
final _that = this;
switch (_that) {
case _BibleSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BibleSettings value)?  $default,){
final _that = this;
switch (_that) {
case _BibleSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? versionId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BibleSettings() when $default != null:
return $default(_that.versionId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? versionId)  $default,) {final _that = this;
switch (_that) {
case _BibleSettings():
return $default(_that.versionId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? versionId)?  $default,) {final _that = this;
switch (_that) {
case _BibleSettings() when $default != null:
return $default(_that.versionId);case _:
  return null;

}
}

}

/// @nodoc


class _BibleSettings extends BibleSettings {
  const _BibleSettings({this.versionId}): super._();
  

@override final  String? versionId;

/// Create a copy of BibleSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BibleSettingsCopyWith<_BibleSettings> get copyWith => __$BibleSettingsCopyWithImpl<_BibleSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BibleSettings&&(identical(other.versionId, versionId) || other.versionId == versionId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,versionId);
}

@override
String toString() {
    return 'BibleSettings(versionId: $versionId)';
}


}

/// @nodoc
abstract mixin class _$BibleSettingsCopyWith<$Res> implements $BibleSettingsCopyWith<$Res> {
  factory _$BibleSettingsCopyWith(_BibleSettings value, $Res Function(_BibleSettings) _then) = __$BibleSettingsCopyWithImpl;
@override @useResult
$Res call({
 String? versionId
});




}
/// @nodoc
class __$BibleSettingsCopyWithImpl<$Res>
    implements _$BibleSettingsCopyWith<$Res> {
  __$BibleSettingsCopyWithImpl(this._self, this._then);

  final _BibleSettings _self;
  final $Res Function(_BibleSettings) _then;

/// Create a copy of BibleSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? versionId = freezed,}) {
  return _then(_BibleSettings(
versionId: freezed == versionId ? _self.versionId : versionId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
