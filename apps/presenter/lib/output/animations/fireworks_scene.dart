import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/animation_scene.dart';

class FireworksScene extends AnimationScene {
  new();

  static const _launchers = 6;
  static const _sparks = 30;
  static const double _cycle = 3.6;
  static const double _climb = 0.9;
  static const double _glow = 1.9;
  static const double _gravity = 0.05;
  static const _colors = [
    Color(0xFFFFD75E),
    Color(0xFFFF6B8B),
    Color(0xFF6EC6FF),
    Color(0xFF7CF0B4),
    Color(0xFFC9A2FF),
    Color(0xFFFFFFFF),
  ];

  final _trail = Paint()..strokeCap = StrokeCap.round;
  final _dot = Paint();

  @override
  void paint(Canvas canvas, Size size, double seconds) {
    for (var launcher = 0; launcher < _launchers; launcher++) {
      final time = seconds - launcher * _cycle / _launchers;
      if (time < 0) continue;
      _paintRocket(
        canvas,
        size,
        Random(launcher + time ~/ _cycle * _launchers),
        time % _cycle,
      );
    }
  }

  void _paintRocket(Canvas canvas, Size size, Random random, double time) {
    final target = Offset(
      (0.1 + random.nextDouble() * 0.8) * size.width,
      (0.14 + random.nextDouble() * 0.42) * size.height,
    );
    final color = _colors[random.nextInt(_colors.length)];
    final radius = (0.17 + random.nextDouble() * 0.12) * size.height;
    if (time < _climb) {
      _paintClimb(canvas, size, target, color, time / _climb);
      return;
    }
    final age = (time - _climb) / _glow;
    if (age < 1) _paintBurst(canvas, size, target, color, radius, age);
  }

  void _paintClimb(
    Canvas canvas,
    Size size,
    Offset target,
    Color color,
    double progress,
  ) {
    final eased = 1 - pow(1 - progress, 2).toDouble();
    final y = size.height + (target.dy - size.height) * eased;
    canvas.drawLine(
      Offset(target.dx, y),
      Offset(target.dx, y + size.height * 0.05 * (1 - progress)),
      _trail
        ..color = color
        ..strokeWidth = size.height * 0.005,
    );
  }

  void _paintBurst(
    Canvas canvas,
    Size size,
    Offset center,
    Color color,
    double radius,
    double age,
  ) {
    final reach = 1 - pow(1 - age, 3).toDouble();
    final tail = 1 - pow(1 - max(0, age - 0.12), 3).toDouble();
    final fall = Offset(0, age * age * _gravity * size.height);
    final alpha = 1 - age * age;
    _trail
      ..color = color.withValues(alpha: alpha * 0.6)
      ..strokeWidth = size.height * 0.004;
    _dot.color = color.withValues(alpha: alpha);
    for (var spark = 0; spark < _sparks; spark++) {
      final length = radius * (spark.isEven ? 1 : 0.62);
      final direction = Offset.fromDirection(spark * 2 * pi / _sparks);
      final head = center + direction * (length * reach) + fall;
      canvas
        ..drawLine(center + direction * (length * tail) + fall, head, _trail)
        ..drawCircle(head, size.height * 0.0055, _dot);
    }
  }
}
