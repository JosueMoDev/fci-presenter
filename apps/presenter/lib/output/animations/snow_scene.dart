import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

class SnowScene extends DriftingScene {
  new()
    : super(
        count: 90,
        speed: (from: 0.05, to: 0.12),
        size: (from: 0.012, to: 0.05),
        sway: (from: 0.01, to: 0.035),
        spin: (from: 0.2, to: 0.8),
      );

  static const double _smallestFlake = 0.026;
  static const _arms = 6;
  static final Path _flake = _createFlake();

  final _snowball = Paint()..color = const Color(0xCCFFFFFF);
  final _lines = Paint()
    ..color = const Color(0xE6E8F4FF)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 0.07;

  static Path _createFlake() {
    final path = Path();
    for (var arm = 0; arm < _arms; arm++) {
      final angle = arm * 2 * pi / _arms;
      Offset along(double distance, [double turn = 0]) =>
          Offset.fromDirection(angle + turn, distance);
      final fork = along(0.28);
      path
        ..moveTo(0, 0)
        ..lineTo(along(0.5).dx, along(0.5).dy)
        ..moveTo(fork.dx, fork.dy)
        ..lineTo(along(0.44, 0.38).dx, along(0.44, 0.38).dy)
        ..moveTo(fork.dx, fork.dy)
        ..lineTo(along(0.44, -0.38).dx, along(0.44, -0.38).dy);
    }
    return path;
  }

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    if (piece.size < _smallestFlake) {
      canvas.drawCircle(Offset.zero, 0.3, _snowball);
      return;
    }
    canvas
      ..rotate(piece.turnAt(seconds))
      ..drawPath(_flake, _lines);
  }
}
