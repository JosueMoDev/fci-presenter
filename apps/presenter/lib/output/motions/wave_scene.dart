import 'dart:math';

import 'package:flutter/painting.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_scene.dart';

class WaveScene extends MotionScene {
  const new();

  static const _segments = 160;
  static const double _turn = 2 * pi;
  static const List<({double delay, double width, double alpha})> _lines = [
    (delay: 0.0, width: 0.008, alpha: 0.7),
    (delay: 0.5, width: 0.005, alpha: 0.35),
    (delay: 1.0, width: 0.004, alpha: 0.2),
  ];

  @override
  void paint(Canvas canvas, Size size, double beat, MotionPalette palette) {
    final reach = size.height * (0.17 + 0.1 * MotionScene.pulseAt(beat));
    for (final (index, line) in _lines.indexed.toList().reversed) {
      final path = Path();
      for (var step = 0; step <= _segments; step++) {
        final x = step / _segments;
        final y = size.height / 2 - reach * _heightAt(x, beat - line.delay);
        step == 0 ? path.moveTo(0, y) : path.lineTo(x * size.width, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = size.height * line.width
          ..color = palette
              .at(index / (_lines.length - 1))
              .withValues(alpha: line.alpha),
      );
    }
  }

  double _heightAt(double x, double beat) =>
      pow(sin(x * pi), 1.4) *
      (0.5 * sin(x * _turn * 5 + beat * _turn / 4) +
          0.35 * sin(x * _turn * 9 - beat * _turn / 8) +
          0.25 * sin(x * _turn * 2 + beat * _turn / 16));
}
