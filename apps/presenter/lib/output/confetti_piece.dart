import 'dart:math';
import 'dart:ui';

enum ConfettiShape { strip, square, circle }

class ConfettiPiece {
  const new({
    required this.x,
    required this.start,
    required this.speed,
    required this.size,
    required this.sway,
    required this.spin,
    required this.phase,
    required this.shape,
    required this.color,
  });

  factory random(Random random) => ConfettiPiece(
    x: random.nextDouble(),
    start: random.nextDouble(),
    speed: 0.09 + random.nextDouble() * 0.12,
    size: 0.014 + random.nextDouble() * 0.014,
    sway: 0.008 + random.nextDouble() * 0.022,
    spin: 1.2 + random.nextDouble() * 2.6,
    phase: random.nextDouble() * 2 * pi,
    shape: ConfettiShape.values[random.nextInt(ConfettiShape.values.length)],
    color: _colors[random.nextInt(_colors.length)],
  );

  static const _colors = [
    Color(0xFFFFD23F),
    Color(0xFFFF5D8F),
    Color(0xFF4DA3FF),
    Color(0xFF3CCFA4),
    Color(0xFFFF8C42),
    Color(0xFFB388FF),
    Color(0xFFFFFFFF),
  ];
  static const double _margin = 0.05;

  final double x;
  final double start;
  final double speed;
  final double size;
  final double sway;
  final double spin;
  final double phase;
  final ConfettiShape shape;
  final Color color;

  Offset? positionAt(double seconds) {
    final fallen = seconds * speed - start;
    if (fallen < 0) return null;
    return Offset(
      x + sin(seconds * 1.4 + phase) * sway,
      fallen % 1 * (1 + _margin * 2) - _margin,
    );
  }

  double angleAt(double seconds) => phase + seconds * spin * 0.5;

  double flipAt(double seconds) => cos(phase + seconds * spin);
}
