import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class BlueAndWhiteScene extends DriftingScene {
  new()
    : super(
        count: 52,
        speed: (from: 0.07, to: 0.15),
        size: (from: 0.05, to: 0.1),
        sway: (from: 0.01, to: 0.03),
        spin: (from: 1, to: 2.4),
      );

  static const _blue = Color(0xFF4997D0);
  static const _white = Color(0xFFFFFFFF);
  static const _flagEvery = 3;
  static const _steps = 12;
  static const double _tilt = 0.35;
  static const double _wave = 0.05;
  static const _bands = <Color>[_blue, _white, _blue];

  final _cloth = Paint();
  final _ribbon = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 0.09;

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    canvas.rotate(piece.swingAt(seconds) * _tilt);
    if (piece.variant % _flagEvery == 0) {
      _drawFlag(canvas, piece.turnAt(seconds) * 4);
    } else {
      _drawRibbon(canvas, piece, seconds);
    }
  }

  void _drawFlag(Canvas canvas, double phase) {
    const width = 1 / 3;
    for (final (index, color) in _bands.indexed) {
      final left = index * width - 0.5;
      canvas.drawPath(_band(left, left + width, phase), _cloth..color = color);
    }
  }

  Path _band(double left, double right, double phase) {
    const steps = _steps ~/ 3;
    double wave(double x) => sin(x * 2 * pi + phase) * _wave;
    final xs = [
      for (var step = 0; step <= steps; step++)
        left + (right - left) * step / steps,
    ];
    return Path()..addPolygon([
      for (final x in xs) Offset(x, wave(x) - 0.31),
      for (final x in xs.reversed) Offset(x, wave(x) + 0.31),
    ], true);
  }

  void _drawRibbon(Canvas canvas, DriftingPiece piece, double seconds) {
    final phase = piece.turnAt(seconds) * 3;
    final path = Path()
      ..addPolygon([
        for (var step = 0; step <= _steps; step++)
          Offset(sin(step * 0.95 + phase) * 0.14, step / _steps - 0.5),
      ], false);
    canvas.drawPath(
      path,
      _ribbon..color = piece.variant.isEven ? _blue : _white,
    );
  }
}
