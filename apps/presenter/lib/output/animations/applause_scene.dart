import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class ApplauseScene extends DriftingScene {
  new()
    : super(
        count: 24,
        speed: (from: 0.06, to: 0.12),
        size: (from: 0.1, to: 0.15),
        sway: (from: 0.004, to: 0.015),
        spin: (from: 7, to: 9),
        isRising: true,
      );

  static const double _lean = 0.5;
  static const double _tilt = 0.22;
  static const double _opening = 0.16;
  static const double _sparkBelow = 0.35;
  static const double _fingerWidth = 0.09;
  static const double _edgeWidth = 0.035;
  static const _front = Color(0xFFFFCB4C);
  static const _back = Color(0xFFF2AC3C);
  static const _edge = Color(0xFFC77A1C);
  static const _fingers = <({Offset from, Offset to})>[
    (from: Offset(-0.09, -0.02), to: Offset(-0.12, -0.3)),
    (from: Offset(-0.02, -0.04), to: Offset(-0.03, -0.38)),
    (from: Offset(0.05, -0.02), to: Offset(0.06, -0.35)),
    (from: Offset(0.11, 0.02), to: Offset(0.14, -0.26)),
    (from: Offset(-0.08, 0.2), to: Offset(-0.23, 0)),
  ];
  static final RRect _palm = RRect.fromLTRBR(
    -0.14,
    -0.06,
    0.16,
    0.32,
    const Radius.circular(0.12),
  );

  final _skin = Paint();
  final _finger = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _spark = Paint()
    ..color = const Color(0xFFFFF3C4)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 0.04;

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    final distance = piece.swingAt(seconds).abs();
    canvas.rotate(piece.variant.isEven ? _lean : -_lean);
    _drawHand(canvas, _back, distance, side: 1);
    _drawHand(canvas, _front, distance, side: -1);
    if (distance < _sparkBelow) _drawSparks(canvas);
  }

  void _drawHand(
    Canvas canvas,
    Color color,
    double distance, {
    required double side,
  }) {
    canvas
      ..save()
      ..translate(side * (0.045 + distance * _opening), side * -0.035)
      ..rotate(side * _tilt * distance)
      ..scale(-side, 1);
    _drawShape(canvas, _edge, _edgeWidth);
    _drawShape(canvas, color, 0);
    canvas.restore();
  }

  void _drawShape(Canvas canvas, Color color, double extra) {
    _finger
      ..color = color
      ..strokeWidth = _fingerWidth + extra;
    for (final finger in _fingers) {
      canvas.drawLine(finger.from, finger.to, _finger);
    }
    canvas.drawRRect(_palm.inflate(extra / 2), _skin..color = color);
  }

  void _drawSparks(Canvas canvas) {
    for (final turn in [-0.5, 0.0, 0.5]) {
      final angle = turn - pi / 2;
      canvas.drawLine(
        Offset.fromDirection(angle, 0.47),
        Offset.fromDirection(angle, 0.58),
        _spark,
      );
    }
  }
}
