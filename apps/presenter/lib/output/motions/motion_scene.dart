import 'dart:math';

import 'package:flutter/painting.dart';
import 'package:presenter/output/motions/motion_palette.dart';

abstract class MotionScene {
  const new();

  static const double _rise = 0.18;

  void paint(Canvas canvas, Size size, double beat, MotionPalette palette);

  static double levelAt(double x, int index, double beat) {
    final edge = (x * 2 - 1).abs();
    final wave =
        0.5 +
        0.28 * sin(index * 1.7 + beat * pi / 2) +
        0.22 * sin(index * 0.63 - beat * pi / 4);
    return (1 - 0.55 * edge) * wave * (0.6 + 0.4 * pulseAt(beat));
  }

  static double pulseAt(double beat) {
    final moment = beat - beat.floorToDouble();
    return moment < _rise
        ? sin(moment / _rise * pi / 2)
        : pow((1 - moment) / (1 - _rise), 2).toDouble();
  }
}
