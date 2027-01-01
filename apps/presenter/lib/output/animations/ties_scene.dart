import 'dart:ui';

import 'package:presenter/output/animations/drifting_piece.dart';
import 'package:presenter/output/animations/drifting_scene.dart';

typedef _TieColors = ({Color cloth, Color stripe});

class TiesScene extends DriftingScene {
  new()
    : super(
        count: 26,
        speed: (from: 0.07, to: 0.14),
        size: (from: 0.09, to: 0.15),
        sway: (from: 0.008, to: 0.025),
        spin: (from: 0.8, to: 1.6),
      );

  static const _colors = <_TieColors>[
    (cloth: Color(0xFF2F6FDE), stripe: Color(0xFFBFD6FF)),
    (cloth: Color(0xFFD63B4B), stripe: Color(0xFFFFD0D4)),
    (cloth: Color(0xFF1F9E7A), stripe: Color(0xFFC4F2E3)),
    (cloth: Color(0xFFF0A32F), stripe: Color(0xFFFFF0CF)),
  ];
  static const double _tilt = 0.35;
  static final Path _knot = Path()
    ..addPolygon(const [
      Offset(-0.1, -0.5),
      Offset(0.1, -0.5),
      Offset(0.06, -0.33),
      Offset(-0.06, -0.33),
    ], true);
  static final Path _blade = Path()
    ..addPolygon(const [
      Offset(-0.06, -0.31),
      Offset(0.06, -0.31),
      Offset(0.15, 0.36),
      Offset(0, 0.5),
      Offset(-0.15, 0.36),
    ], true);
  static final Path _stripes = _createStripes();

  final _paint = Paint();

  static Path _createStripes() {
    final bands = Path();
    for (final top in [-0.22, -0.02, 0.18]) {
      bands.addPolygon([
        Offset(-0.2, top + 0.12),
        Offset(0.2, top),
        Offset(0.2, top + 0.06),
        Offset(-0.2, top + 0.18),
      ], true);
    }
    return Path.combine(PathOperation.intersect, _blade, bands);
  }

  @override
  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds) {
    final colors = piece.pick(_colors);
    canvas
      ..rotate(piece.swingAt(seconds) * _tilt)
      ..drawPath(_blade, _paint..color = colors.cloth)
      ..drawPath(_knot, _paint)
      ..drawPath(_stripes, _paint..color = colors.stripe);
  }
}
