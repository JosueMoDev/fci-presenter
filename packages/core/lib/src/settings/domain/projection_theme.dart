import 'package:freezed_annotation/freezed_annotation.dart';

part 'projection_theme.freezed.dart';

enum TextFamily { sans, serif }

enum TextThickness { regular, bold }

enum TextScale { large, medium, small }

enum TextTone { white, cream, lilac }

enum TextPlacement { center, justified }

@Freezed(fromJson: false, toJson: false)
abstract class ProjectionTheme with _$ProjectionTheme {
  const factory({
    @Default(TextFamily.sans) TextFamily family,
    @Default(TextThickness.regular) TextThickness thickness,
    @Default(TextScale.large) TextScale scale,
    @Default(TextTone.white) TextTone tone,
    @Default(TextPlacement.center) TextPlacement placement,
    @Default(false) bool hasShadow,
  }) = _ProjectionTheme;

  const new _();

  factory fromJson(Map<String, Object?> json) {
    const initial = ProjectionTheme();
    return ProjectionTheme(
      family: _named(TextFamily.values, json['family']) ?? initial.family,
      thickness:
          _named(TextThickness.values, json['thickness']) ?? initial.thickness,
      scale: _named(TextScale.values, json['scale']) ?? initial.scale,
      tone: _named(TextTone.values, json['tone']) ?? initial.tone,
      placement:
          _named(TextPlacement.values, json['placement']) ?? initial.placement,
      hasShadow: json['hasShadow'] == true,
    );
  }

  Map<String, Object?> toJson() => {
    'family': family.name,
    'thickness': thickness.name,
    'scale': scale.name,
    'tone': tone.name,
    'placement': placement.name,
    'hasShadow': hasShadow,
  };

  static T? _named<T extends Enum>(List<T> values, Object? name) =>
      values.where((value) => value.name == name).firstOrNull;
}
