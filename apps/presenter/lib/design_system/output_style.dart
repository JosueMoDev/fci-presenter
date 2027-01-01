import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/design_system/reading_style.dart';

abstract final class OutputStyle {
  static const double marginFactor = 0.05;
  static const double maxLineHeightFactor = 0.15;
  static const double maxReferenceLineHeightFactor = 0.05;
  static const double referenceGapFactor = 0.03;
  static const double referenceToTextRatio = 0.6;
  static const double lineHeight = 1.2;

  static const double _shadowOffsetFactor = 0.04;
  static const double _shadowBlurFactor = 0.12;

  static const String? _sansFamily = kIsWeb ? AppTheme.family : null;

  static const _haloBlurFactors = [0.06, 0.14, 0.3];

  static const warmLine = Color(0xFFFFB457);
  static const red = Color(0xFFFF5247);
  static const black = Color(0xFF000000);

  static TextStyle text(
    double fontSize, [
    ProjectionTheme theme = const ProjectionTheme(),
  ]) => TextStyle(
    inherit: false,
    color: colorOf(theme.tone),
    fontSize: fontSize,
    fontFamily: theme.family == TextFamily.serif
        ? ReadingStyle.family
        : _sansFamily,
    fontFamilyFallback: theme.family == TextFamily.serif
        ? ReadingStyle.fallback
        : null,
    fontWeight: switch (theme.thickness) {
      TextThickness.regular => FontWeight.w400,
      TextThickness.bold => FontWeight.w700,
    },
    height: lineHeight,
    textBaseline: TextBaseline.alphabetic,
    shadows: theme.hasShadow
        ? [
            Shadow(
              color: const Color(0xCC000000),
              offset: Offset(0, fontSize * _shadowOffsetFactor),
              blurRadius: fontSize * _shadowBlurFactor,
            ),
          ]
        : null,
  );

  static TextStyle ending(double fontSize, ProjectionTheme theme) =>
      text(fontSize, theme.copyWith(hasShadow: false)).copyWith(color: red);

  static TextStyle endingHalo(double fontSize, ProjectionTheme theme) =>
      ending(fontSize, theme).copyWith(
        shadows: [
          for (final blur in _haloBlurFactors)
            Shadow(color: const Color(0xE6000000), blurRadius: fontSize * blur),
        ],
      );

  static Color colorOf(TextTone tone) => switch (tone) {
    TextTone.white => const Color(0xFFFFFFFF),
    TextTone.cream => const Color(0xFFFFF1CC),
    TextTone.lilac => const Color(0xFFE9E0FF),
  };

  static double scaleOf(TextScale scale) => switch (scale) {
    TextScale.large => 1,
    TextScale.medium => 0.8,
    TextScale.small => 0.6,
  };

  static TextAlign alignOf(TextPlacement placement) => switch (placement) {
    TextPlacement.center => TextAlign.center,
    TextPlacement.justified => TextAlign.justify,
  };
}
