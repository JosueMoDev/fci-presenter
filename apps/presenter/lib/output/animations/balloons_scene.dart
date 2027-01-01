import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class BalloonsScene extends DriftingScene {
  new()
    : super(
        count: 26,
        speed: (from: 0.06, to: 0.13),
        size: (from: 0.13, to: 0.22),
        sway: (from: 0.008, to: 0.025),
        spin: (from: 0.8, to: 1.5),
        isRising: true,
      );

  static const _colors = [
    Color(0xFFFF5470),
    Color(0xFF3E9BFF),
    Color(0xFFFFC93C),
    Color(0xFF35C48D),
    Color(0xFFA978F5),
    Color(0xFFFF8E3C),
  ];
  static const double _tilt = 0.12;
  static const _body = Rect.fromLTRB(-0.24, -0.5, 0.24, 0.08);
  static final Path _knot = Path()
    ..addPolygon(const [
      Offset(0, 0.05),
      Offset(0.045, 0.13),
      Offset(-0.045, 0.13),
    ], true);
  static final Path _string = Path()
    ..moveTo(0, 0.13)
    ..cubicTo(0.07, 0.24, -0.07, 0.36, 0, 0.5);

  final _paint = Paint();
  final _shine = Paint()..color = const Color(0x66FFFFFF);
  final _line = Paint()
    ..color = const Color(0xB3FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.012;

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    canvas
      ..rotate(piece.swingAt(seconds) * _tilt)
      ..drawPath(_string, _line)
      ..drawPath(_knot, _paint..color = piece.pick(_colors))
      ..drawOval(_body, _paint)
      ..drawOval(const Rect.fromLTRB(-0.15, -0.41, -0.05, -0.23), _shine);
  }
}
