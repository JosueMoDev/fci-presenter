import 'package:flutter/painting.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_scene.dart';

class MirrorScene extends MotionScene {
  const new();

  static const _bars = 36;
  static const double _share = 0.5;

  @override
  void paint(Canvas canvas, Size size, double beat, MotionPalette palette) {
    final slot = size.width / _bars;
    for (var index = 0; index < _bars; index++) {
      final x = index / (_bars - 1);
      final height =
          size.height * (0.06 + 0.66 * MotionScene.levelAt(x, index, beat));
      final bar = Rect.fromCenter(
        center: Offset((index + 0.5) * slot, size.height / 2),
        width: slot * _share,
        height: height,
      );
      final color = palette.at((x * 2 - 1).abs());
      canvas.drawRRect(
        RRect.fromRectAndRadius(bar, Radius.circular(bar.width / 2)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.25),
              color.withValues(alpha: 0.65),
              color.withValues(alpha: 0.25),
            ],
          ).createShader(bar),
      );
    }
  }
}
