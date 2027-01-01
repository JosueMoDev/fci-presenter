import 'package:core/src/assets/domain/asset_location.dart';
import 'package:core/src/bible/domain/bible_version.dart';
import 'package:core/src/clock/domain/service_clock.dart';
import 'package:core/src/projection/domain/occasion_animation.dart';
import 'package:core/src/settings/domain/appearance.dart';
import 'package:core/src/settings/domain/image_shade.dart';
import 'package:core/src/settings/domain/output_text_size.dart';
import 'package:core/src/settings/domain/projection_theme.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class AppSettings with _$AppSettings {
  const factory({
    String? defaultVersionId,
    @Default(ProjectionTheme()) ProjectionTheme theme,
    AssetLocation? assetLocation,
    @Default(Appearance.system) Appearance appearance,
    @Default(<String, OutputTextSize>{})
    Map<String, OutputTextSize> outputTextSizes,
    @Default(<String, ImageShade>{}) Map<String, ImageShade> outputImageShades,
    @Default(ServiceClock.defaultMinutes) int timerMinutes,
    int? exactTimer,
    @Default(true) bool isAlarmOn,
    @Default(OccasionAnimation.confetti) OccasionAnimation animation,
  }) = _AppSettings;

  const new _();

  factory fromJson(Map<String, Object?> json) => AppSettings(
    defaultVersionId: switch (json['defaultVersionId']) {
      final String id => id,
      _ => null,
    },
    theme: switch (json['theme']) {
      final Map<String, Object?> theme => ProjectionTheme.fromJson(theme),
      _ => const ProjectionTheme(),
    },
    assetLocation: AssetLocation.tryFromJson(json['assetLocation']),
    appearance:
        Appearance.values.asNameMap()[json['appearance']] ?? Appearance.system,
    outputTextSizes: _perOutput(
      json['outputTextSizes'],
      OutputTextSize.tryFromPercent,
    ),
    outputImageShades: _perOutput(
      json['outputImageShades'],
      ImageShade.tryFromPercent,
    ),
    timerMinutes: switch (json['timerMinutes']) {
      final int minutes
          when minutes >= ServiceClock.minMinutes &&
              minutes <= ServiceClock.maxMinutes =>
        minutes,
      _ => ServiceClock.defaultMinutes,
    },
    exactTimer: switch (json['exactTimer']) {
      final int seconds
          when seconds >= ServiceClock.minSeconds &&
              seconds <= ServiceClock.maxSeconds =>
        seconds,
      _ => null,
    },
    isAlarmOn: json['isAlarmOn'] != false,
    animation:
        OccasionAnimation.values.asNameMap()[json['animation']] ??
        OccasionAnimation.confetti,
  );

  String get versionId => defaultVersionId ?? BibleVersion.defaultId;

  int get timerSeconds =>
      exactTimer ?? timerMinutes * Duration.secondsPerMinute;

  OutputTextSize textSizeOf(String outputId) =>
      outputTextSizes[outputId] ?? OutputTextSize.normal;

  ImageShade imageShadeOf(String outputId) =>
      outputImageShades[outputId] ?? ImageShade.full;

  Map<String, Object?> toJson() => {
    'defaultVersionId': defaultVersionId,
    'theme': theme.toJson(),
    'assetLocation': assetLocation?.toJson(),
    'appearance': appearance.name,
    'outputTextSizes': {
      for (final MapEntry(key: id, value: size) in outputTextSizes.entries)
        id: size.percent,
    },
    'outputImageShades': {
      for (final MapEntry(key: id, value: shade) in outputImageShades.entries)
        id: shade.percent,
    },
    'timerMinutes': timerMinutes,
    'exactTimer': exactTimer,
    'isAlarmOn': isAlarmOn,
    'animation': animation.name,
  };

  static Map<String, T> _perOutput<T extends Object>(
    Object? json,
    T? Function(Object? percent) read,
  ) => {
    if (json is Map<String, Object?>)
      for (final MapEntry(key: id, value: percent) in json.entries)
        id: ?read(percent),
  };
}
