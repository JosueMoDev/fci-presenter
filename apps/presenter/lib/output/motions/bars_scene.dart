import 'dart:math';

import 'package:flutter/painting.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_scene.dart';

class BarsScene extends MotionScene {
  const new();

  static const _bars = 36;
  static const double _floor = 0.88;

  @override
  void paint(Canvas canvas, Size size, double beat, MotionPalette palette) {
    for (var index = 0; index < _bars; index++) {
      final x = index / (_bars - 1);
      _paintBar(
        canvas,
        size,
        index,
        0.05 + 0.5 * MotionScene.levelAt(x, index, beat),
        palette.at((x * 2 - 1).abs()),
      );
    }
  }

  void _paintBar(
    Canvas canvas,
    Size size,
    int index,
    double height,
    Color color,
  ) {
    final slot = size.width / _bars;
    final width = slot * 0.64;
    final floor = size.height * _floor;
    final bar = Rect.fromLTWH(
      index * slot + slot * 0.18,
      floor - size.height * height,
      width,
      size.height * height,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(
          bar,
          topLeft: Radius.circular(width * 0.3),
          topRight: Radius.circular(width * 0.3),
        ),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.65),
              color.withValues(alpha: 0.18),
            ],
          ).createShader(bar),
      )
      ..drawRect(
        Rect.fromLTWH(
          bar.left,
          floor + size.height * 0.006,
          width,
          size.height * min(height * 0.25, 0.1),
        ),
        Paint()..color = color.withValues(alpha: 0.1),
      );
  }
}
