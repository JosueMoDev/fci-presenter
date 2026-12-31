import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class FlowersScene extends DriftingScene {
  new()
    : super(
        count: 46,
        speed: (from: 0.06, to: 0.13),
        size: (from: 0.035, to: 0.085),
        sway: (from: 0.015, to: 0.04),
        spin: (from: 0.4, to: 1.4),
      );

  static const _colors = [
    Color(0xFFFF9EBB),
    Color(0xFFFFFFFF),
    Color(0xFFFFC857),
    Color(0xFFD9A5F5),
    Color(0xFFFF7A8A),
  ];
  static const _petals = 5;
  static const _loosePetalEvery = 3;
  static const _petal = Rect.fromLTRB(-0.15, -0.5, 0.15, -0.06);

  final _paint = Paint();
  final _center = Paint()..color = const Color(0xFFE8932F);

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    canvas.rotate(piece.turnAt(seconds));
    _paint.color = piece.pick(_colors);
    if (piece.variant % _loosePetalEvery == 0) {
      canvas
        ..scale(1, piece.flipAt(seconds))
        ..drawOval(_petal, _paint);
      return;
    }
    for (var petal = 0; petal < _petals; petal++) {
      canvas
        ..drawOval(_petal, _paint)
        ..rotate(2 * pi / _petals);
    }
    canvas.drawCircle(Offset.zero, 0.12, _center);
  }
}
