import 'dart:math';
import 'dart:ui';

class DriftingPiece {
  const new({
    required this.x,
    required this.start,
    required this.speed,
    required this.size,
    required this.sway,
    required this.spin,
    required this.phase,
    required this.variant,
  });

  static const double _margin = 0.12;
  static const double _swayPace = 1.4;

  final double x;
  final double start;
  final double speed;
  final double size;
  final double sway;
  final double spin;
  final double phase;
  final int variant;

  Offset? positionAt(double seconds, {bool isRising = false}) {
    final travelled = seconds * speed - start;
    if (travelled < 0) return null;
    final fallen = travelled % 1 * (1 + _margin * 2) - _margin;
    return Offset(
      x + sin(seconds * _swayPace + phase) * sway,
      isRising ? 1 - fallen : fallen,
    );
  }

  double swingAt(double seconds) => sin(phase + seconds * spin);

  double turnAt(double seconds) => phase + seconds * spin * 0.5;

  double flipAt(double seconds) => cos(phase + seconds * spin);

  T pick<T>(List<T> options) => options[variant % options.length];
}
