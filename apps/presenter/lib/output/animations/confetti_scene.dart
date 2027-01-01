import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class ConfettiScene extends DriftingScene {
  new()
    : super(
        count: 110,
        speed: (from: 0.09, to: 0.21),
        size: (from: 0.014, to: 0.028),
        sway: (from: 0.008, to: 0.03),
        spin: (from: 1.2, to: 3.8),
      );

  static const _colors = [
    Color(0xFFFFD23F),
    Color(0xFFFF5D8F),
    Color(0xFF4DA3FF),
    Color(0xFF3CCFA4),
    Color(0xFFFF8C42),
    Color(0xFFB388FF),
    Color(0xFFFFFFFF),
  ];
  static const _strip = Rect.fromLTRB(-0.85, -0.5, 0.85, 0.5);
  static const _square = Rect.fromLTRB(-0.5, -0.5, 0.5, 0.5);

  final _paint = Paint();

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    canvas
      ..rotate(piece.turnAt(seconds))
      ..scale(1, piece.flipAt(seconds));
    _paint.color = piece.pick(_colors);
    switch (piece.variant % 3) {
      case 0:
        canvas.drawRect(_strip, _paint);
      case 1:
        canvas.drawRect(_square, _paint);
      default:
        canvas.drawCircle(Offset.zero, 0.5, _paint);
    }
  }
}
