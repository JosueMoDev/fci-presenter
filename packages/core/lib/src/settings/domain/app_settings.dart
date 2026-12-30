import 'package:core/src/assets/domain/asset_location.dart';
import 'package:core/src/bible/domain/bible_version.dart';
import 'package:core/src/settings/domain/appearance.dart';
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
    outputTextSizes: _textSizesFrom(json['outputTextSizes']),
  );

  String get versionId => defaultVersionId ?? BibleVersion.defaultId;

  OutputTextSize textSizeOf(String outputId) =>
      outputTextSizes[outputId] ?? OutputTextSize.normal;

  Map<String, Object?> toJson() => {
    'defaultVersionId': defaultVersionId,
    'theme': theme.toJson(),
    'assetLocation': assetLocation?.toJson(),
    'appearance': appearance.name,
    'outputTextSizes': {
      for (final MapEntry(key: id, value: size) in outputTextSizes.entries)
        id: size.percent,
    },
  };

  static Map<String, OutputTextSize> _textSizesFrom(Object? json) => {
    if (json is Map<String, Object?>)
      for (final MapEntry(key: id, value: percent) in json.entries)
        id: ?OutputTextSize.tryFromPercent(percent),
  };
}
