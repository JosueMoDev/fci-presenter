import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class HeartsScene extends DriftingScene {
  new()
    : super(
        count: 42,
        speed: (from: 0.07, to: 0.15),
        size: (from: 0.03, to: 0.085),
        sway: (from: 0.01, to: 0.03),
        spin: (from: 1, to: 2.2),
        isRising: true,
      );

  static const _colors = [
    Color(0xFFFF4D6D),
    Color(0xFFFF8FA3),
    Color(0xFFE63462),
    Color(0xFFFFB3C6),
  ];
  static const double _tilt = 0.25;
  static const double _beat = 0.08;
  static final Path _heart = Path()
    ..moveTo(0, 0.46)
    ..cubicTo(-0.75, -0.02, -0.46, -0.5, -0.2, -0.46)
    ..cubicTo(-0.08, -0.45, -0.02, -0.36, 0, -0.28)
    ..cubicTo(0.02, -0.36, 0.08, -0.45, 0.2, -0.46)
    ..cubicTo(0.46, -0.5, 0.75, -0.02, 0, 0.46)
    ..close();

  final _paint = Paint();
  final _shine = Paint()..color = const Color(0x66FFFFFF);

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    canvas
      ..rotate(piece.swingAt(seconds) * _tilt)
      ..scale(1 + piece.flipAt(seconds * 2) * _beat)
      ..drawPath(_heart, _paint..color = piece.pick(_colors))
      ..drawCircle(const Offset(-0.22, -0.26), 0.07, _shine);
  }
}
