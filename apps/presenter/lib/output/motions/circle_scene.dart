import 'dart:math';

import 'package:flutter/painting.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_scene.dart';

class CircleScene extends MotionScene {
  const new();

  static const _spokes = 72;
  static const double _turn = 2 * pi;

  @override
  void paint(Canvas canvas, Size size, double beat, MotionPalette palette) {
    final center = size.center(Offset.zero);
    final pulse = MotionScene.pulseAt(beat);
    _paintGlow(canvas, size, center, pulse, palette.first);
    final start = size.height * (0.21 + 0.012 * pulse);
    for (var index = 0; index < _spokes; index++) {
      final angle = index / _spokes * _turn;
      final wave =
          0.5 +
          0.3 * sin(angle * 9 + beat * _turn / 4) +
          0.2 * sin(angle * 4 - beat * _turn / 8);
      final end =
          start + size.height * (0.03 + 0.2 * wave * (0.6 + 0.4 * pulse));
      final direction = Offset(cos(angle), sin(angle));
      canvas.drawLine(
        center + direction * start,
        center + direction * end,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.height * 0.009
          ..color = palette.at((1 - cos(angle)) / 2).withValues(alpha: 0.62),
      );
    }
  }

  void _paintGlow(
    Canvas canvas,
    Size size,
    Offset center,
    double pulse,
    Color color,
  ) {
    final glow = Rect.fromCircle(
      center: center,
      radius: size.height * (0.5 + 0.08 * pulse),
    );
    canvas.drawRect(
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.24), color.withValues(alpha: 0)],
        ).createShader(glow),
    );
  }
}
