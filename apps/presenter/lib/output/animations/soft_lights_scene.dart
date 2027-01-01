import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/animation_scene.dart';

typedef _Light = ({
  Offset center,
  double radius,
  double pace,
  double phase,
  Paint paint,
});

class SoftLightsScene extends AnimationScene {
  new();

  static const _seed = 11;
  static const _count = 22;
  static const double _entrance = 1.5;
  static const double _wander = 0.07;
  static const _colors = [
    Color(0xFFFFD9A0),
    Color(0xFFFFB3D9),
    Color(0xFFB9C7FF),
    Color(0xFFFFF3D6),
  ];

  final List<_Light> _lights = _scatter();

  static List<_Light> _scatter() {
    final random = Random(_seed);
    return List.unmodifiable([
      for (var index = 0; index < _count; index++)
        (
          center: Offset(
            (index + random.nextDouble()) / _count,
            random.nextDouble(),
          ),
          radius: 0.06 + random.nextDouble() * 0.16,
          pace: 0.2 + random.nextDouble() * 0.35,
          phase: random.nextDouble() * 2 * pi,
          paint: _glowOf(_colors[index % _colors.length]),
        ),
    ]);
  }

  static Paint _glowOf(Color color) => Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [
        color.withValues(alpha: 0.5),
        color.withValues(alpha: 0.28),
        color.withValues(alpha: 0),
      ],
      const [0, 0.55, 1],
    );

  @override
  void paint(Canvas canvas, Size size, double seconds) {
    final entrance = min(1, seconds / _entrance).toDouble();
    for (final light in _lights) {
      final angle = light.phase + seconds * light.pace;
      final pulse = 0.8 + sin(angle * 2) * 0.2;
      canvas
        ..save()
        ..translate(
          (light.center.dx + sin(angle) * _wander) * size.width,
          (light.center.dy + cos(angle * 0.8) * _wander) * size.height,
        )
        ..scale(light.radius * size.height * pulse * entrance)
        ..drawCircle(Offset.zero, 1, light.paint)
        ..restore();
    }
  }
}
