import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/design_system/output_backgrounds.dart';

@immutable
class MotionPalette {
  const new({
    required this.background,
    required this.first,
    required this.second,
  });

  factory of(OutputBackgroundStyle style) {
    final (first, second) = switch (style) {
      OutputBackgroundStyle.purple => (
        const Color(0xFFBA8CFF),
        const Color(0xFFFF8CD6),
      ),
      OutputBackgroundStyle.night => (
        const Color(0xFF45A9DE),
        const Color(0xFF4FCBA9),
      ),
      OutputBackgroundStyle.sunset => (
        const Color(0xFFFFAA5A),
        const Color(0xFFFF6E82),
      ),
    };
    return MotionPalette(
      background: style.gradient,
      first: first,
      second: second,
    );
  }

  final LinearGradient background;
  final Color first;
  final Color second;

  Color at(double position) => mix(first, second, position);

  MotionPalette towards(MotionPalette other, double progress) => MotionPalette(
    background:
        LinearGradient.lerp(background, other.background, progress) ??
        other.background,
    first: mix(first, other.first, progress),
    second: mix(second, other.second, progress),
  );

  static Color mix(Color from, Color to, double progress) =>
      Color.lerp(from, to, progress) ?? to;
}
