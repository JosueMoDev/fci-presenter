// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 String? get defaultVersionId; ProjectionTheme get theme; AssetLocation? get assetLocation; Appearance get appearance; Map<String, OutputTextSize> get outputTextSizes; Map<String, ImageShade> get outputImageShades; int get timerMinutes; int? get exactTimer; bool get isAlarmOn; OccasionAnimation get animation;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.defaultVersionId, _this.defaultVersionId) || other.defaultVersionId == _this.defaultVersionId)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.assetLocation, _this.assetLocation) || other.assetLocation == _this.assetLocation)&&(identical(other.appearance, _this.appearance) || other.appearance == _this.appearance)&&const DeepCollectionEquality().equals(other.outputTextSizes, _this.outputTextSizes)&&const DeepCollectionEquality().equals(other.outputImageShades, _this.outputImageShades)&&(identical(other.timerMinutes, _this.timerMinutes) || other.timerMinutes == _this.timerMinutes)&&(identical(other.exactTimer, _this.exactTimer) || other.exactTimer == _this.exactTimer)&&(identical(other.isAlarmOn, _this.isAlarmOn) || other.isAlarmOn == _this.isAlarmOn)&&(identical(other.animation, _this.animation) || other.animation == _this.animation));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.defaultVersionId,_this.theme,_this.assetLocation,_this.appearance,const DeepCollectionEquality().hash(_this.outputTextSizes),const DeepCollectionEquality().hash(_this.outputImageShades),_this.timerMinutes,_this.exactTimer,_this.isAlarmOn,_this.animation);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(defaultVersionId: ${_this.defaultVersionId}, theme: ${_this.theme}, assetLocation: ${_this.assetLocation}, appearance: ${_this.appearance}, outputTextSizes: ${_this.outputTextSizes}, outputImageShades: ${_this.outputImageShades}, timerMinutes: ${_this.timerMinutes}, exactTimer: ${_this.exactTimer}, isAlarmOn: ${_this.isAlarmOn}, animation: ${_this.animation})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String? defaultVersionId, ProjectionTheme theme, AssetLocation? assetLocation, Appearance appearance, Map<String, OutputTextSize> outputTextSizes, Map<String, ImageShade> outputImageShades, int timerMinutes, int? exactTimer, bool isAlarmOn, OccasionAnimation animation
});


$ProjectionThemeCopyWith<$Res> get theme;$AssetLocationCopyWith<$Res>? get assetLocation;

}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultVersionId = freezed,Object? theme = null,Object? assetLocation = freezed,Object? appearance = null,Object? outputTextSizes = null,Object? outputImageShades = null,Object? timerMinutes = null,Object? exactTimer = freezed,Object? isAlarmOn = null,Object? animation = null,}) {
  return _then(AppSettings(
defaultVersionId: freezed == defaultVersionId ? _self.defaultVersionId : defaultVersionId // ignore: cast_nullable_to_non_nullable
as String?,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ProjectionTheme,assetLocation: freezed == assetLocation ? _self.assetLocation : assetLocation // ignore: cast_nullable_to_non_nullable
as AssetLocation?,appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as Appearance,outputTextSizes: null == outputTextSizes ? _self.outputTextSizes : outputTextSizes // ignore: cast_nullable_to_non_nullable
as Map<String, OutputTextSize>,outputImageShades: null == outputImageShades ? _self.outputImageShades : outputImageShades // ignore: cast_nullable_to_non_nullable
as Map<String, ImageShade>,timerMinutes: null == timerMinutes ? _self.timerMinutes : timerMinutes // ignore: cast_nullable_to_non_nullable
as int,exactTimer: freezed == exactTimer ? _self.exactTimer : exactTimer // ignore: cast_nullable_to_non_nullable
as int?,isAlarmOn: null == isAlarmOn ? _self.isAlarmOn : isAlarmOn // ignore: cast_nullable_to_non_nullable
as bool,animation: null == animation ? _self.animation : animation // ignore: cast_nullable_to_non_nullable
as OccasionAnimation,
  ));
}
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectionThemeCopyWith<$Res> get theme {
  
  return $ProjectionThemeCopyWith<$Res>(_self.theme, (value) {
    return _then(_self.copyWith(theme: value));
  });
}/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssetLocationCopyWith<$Res>? get assetLocation {
    if (_self.assetLocation == null) {
    return null;
  }

  return $AssetLocationCopyWith<$Res>(_self.assetLocation!, (value) {
    return _then(_self.copyWith(assetLocation: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? defaultVersionId,  ProjectionTheme theme,  AssetLocation? assetLocation,  Appearance appearance,  Map<String, OutputTextSize> outputTextSizes,  Map<String, ImageShade> outputImageShades,  int timerMinutes,  int? exactTimer,  bool isAlarmOn,  OccasionAnimation animation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.defaultVersionId,_that.theme,_that.assetLocation,_that.appearance,_that.outputTextSizes,_that.outputImageShades,_that.timerMinutes,_that.exactTimer,_that.isAlarmOn,_that.animation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? defaultVersionId,  ProjectionTheme theme,  AssetLocation? assetLocation,  Appearance appearance,  Map<String, OutputTextSize> outputTextSizes,  Map<String, ImageShade> outputImageShades,  int timerMinutes,  int? exactTimer,  bool isAlarmOn,  OccasionAnimation animation)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.defaultVersionId,_that.theme,_that.assetLocation,_that.appearance,_that.outputTextSizes,_that.outputImageShades,_that.timerMinutes,_that.exactTimer,_that.isAlarmOn,_that.animation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? defaultVersionId,  ProjectionTheme theme,  AssetLocation? assetLocation,  Appearance appearance,  Map<String, OutputTextSize> outputTextSizes,  Map<String, ImageShade> outputImageShades,  int timerMinutes,  int? exactTimer,  bool isAlarmOn,  OccasionAnimation animation)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.defaultVersionId,_that.theme,_that.assetLocation,_that.appearance,_that.outputTextSizes,_that.outputImageShades,_that.timerMinutes,_that.exactTimer,_that.isAlarmOn,_that.animation);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings extends AppSettings {
  const _AppSettings({this.defaultVersionId, this.theme = const ProjectionTheme(), this.assetLocation, this.appearance = Appearance.system,  Map<String, OutputTextSize> outputTextSizes = const <String, OutputTextSize>{},  Map<String, ImageShade> outputImageShades = const <String, ImageShade>{}, this.timerMinutes = ServiceClock.defaultMinutes, this.exactTimer, this.isAlarmOn = true, this.animation = OccasionAnimation.confetti}): _outputTextSizes = outputTextSizes,_outputImageShades = outputImageShades,super._();
  

@override final  String? defaultVersionId;
@override@JsonKey() final  ProjectionTheme theme;
@override final  AssetLocation? assetLocation;
@override@JsonKey() final  Appearance appearance;
 final  Map<String, OutputTextSize> _outputTextSizes;
@override@JsonKey() Map<String, OutputTextSize> get outputTextSizes {
  if (_outputTextSizes is EqualUnmodifiableMapView) return _outputTextSizes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_outputTextSizes);
}

 final  Map<String, ImageShade> _outputImageShades;
@override@JsonKey() Map<String, ImageShade> get outputImageShades {
  if (_outputImageShades is EqualUnmodifiableMapView) return _outputImageShades;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_outputImageShades);
}

@override@JsonKey() final  int timerMinutes;
@override final  int? exactTimer;
@override@JsonKey() final  bool isAlarmOn;
@override@JsonKey() final  OccasionAnimation animation;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.defaultVersionId, defaultVersionId) || other.defaultVersionId == defaultVersionId)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.assetLocation, assetLocation) || other.assetLocation == assetLocation)&&(identical(other.appearance, appearance) || other.appearance == appearance)&&const DeepCollectionEquality().equals(other.outputTextSizes, _outputTextSizes)&&const DeepCollectionEquality().equals(other.outputImageShades, _outputImageShades)&&(identical(other.timerMinutes, timerMinutes) || other.timerMinutes == timerMinutes)&&(identical(other.exactTimer, exactTimer) || other.exactTimer == exactTimer)&&(identical(other.isAlarmOn, isAlarmOn) || other.isAlarmOn == isAlarmOn)&&(identical(other.animation, animation) || other.animation == animation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,defaultVersionId,theme,assetLocation,appearance,const DeepCollectionEquality().hash(_outputTextSizes),const DeepCollectionEquality().hash(_outputImageShades),timerMinutes,exactTimer,isAlarmOn,animation);
}

@override
String toString() {
    return 'AppSettings(defaultVersionId: $defaultVersionId, theme: $theme, assetLocation: $assetLocation, appearance: $appearance, outputTextSizes: $outputTextSizes, outputImageShades: $outputImageShades, timerMinutes: $timerMinutes, exactTimer: $exactTimer, isAlarmOn: $isAlarmOn, animation: $animation)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String? defaultVersionId, ProjectionTheme theme, AssetLocation? assetLocation, Appearance appearance, Map<String, OutputTextSize> outputTextSizes, Map<String, ImageShade> outputImageShades, int timerMinutes, int? exactTimer, bool isAlarmOn, OccasionAnimation animation
});


@override $ProjectionThemeCopyWith<$Res> get theme;@override $AssetLocationCopyWith<$Res>? get assetLocation;

}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultVersionId = freezed,Object? theme = null,Object? assetLocation = freezed,Object? appearance = null,Object? outputTextSizes = null,Object? outputImageShades = null,Object? timerMinutes = null,Object? exactTimer = freezed,Object? isAlarmOn = null,Object? animation = null,}) {
  return _then(_AppSettings(
defaultVersionId: freezed == defaultVersionId ? _self.defaultVersionId : defaultVersionId // ignore: cast_nullable_to_non_nullable
as String?,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ProjectionTheme,assetLocation: freezed == assetLocation ? _self.assetLocation : assetLocation // ignore: cast_nullable_to_non_nullable
as AssetLocation?,appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as Appearance,outputTextSizes: null == outputTextSizes ? _self._outputTextSizes : outputTextSizes // ignore: cast_nullable_to_non_nullable
as Map<String, OutputTextSize>,outputImageShades: null == outputImageShades ? _self._outputImageShades : outputImageShades // ignore: cast_nullable_to_non_nullable
as Map<String, ImageShade>,timerMinutes: null == timerMinutes ? _self.timerMinutes : timerMinutes // ignore: cast_nullable_to_non_nullable
as int,exactTimer: freezed == exactTimer ? _self.exactTimer : exactTimer // ignore: cast_nullable_to_non_nullable
as int?,isAlarmOn: null == isAlarmOn ? _self.isAlarmOn : isAlarmOn // ignore: cast_nullable_to_non_nullable
as bool,animation: null == animation ? _self.animation : animation // ignore: cast_nullable_to_non_nullable
as OccasionAnimation,
  ));
}

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectionThemeCopyWith<$Res> get theme {
  
  return $ProjectionThemeCopyWith<$Res>(_self.theme, (value) {
    return _then(_self.copyWith(theme: value));
  });
}/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AssetLocationCopyWith<$Res>? get assetLocation {
    if (_self.assetLocation == null) {
    return null;
  }

  return $AssetLocationCopyWith<$Res>(_self.assetLocation!, (value) {
    return _then(_self.copyWith(assetLocation: value));
  });
}
}

// dart format on
