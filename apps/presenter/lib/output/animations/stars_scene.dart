import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class StarsScene extends DriftingScene {
  new()
    : super(
        count: 56,
        speed: (from: 0.05, to: 0.12),
        size: (from: 0.025, to: 0.085),
        sway: (from: 0.006, to: 0.02),
        spin: (from: 0.6, to: 1.6),
      );

  static const _colors = [
    Color(0xFFFFD84D),
    Color(0xFFFFB627),
    Color(0xFF7FD6FF),
    Color(0xFFFF9BD2),
  ];
  static const _points = 5;
  static const double _twinkle = 0.18;
  static final Path _star = _createStar();

  final _paint = Paint()..strokeJoin = StrokeJoin.round;

  static Path _createStar() => Path()
    ..addPolygon([
      for (var corner = 0; corner < _points * 2; corner++)
        Offset.fromDirection(
          corner * pi / _points - pi / 2,
          corner.isEven ? 0.5 : 0.22,
        ),
    ], true);

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    canvas
      ..rotate(piece.turnAt(seconds))
      ..scale(1 - _twinkle + piece.swingAt(seconds * 3) * _twinkle)
      ..drawPath(_star, _paint..color = piece.pick(_colors));
  }
}
