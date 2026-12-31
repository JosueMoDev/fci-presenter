import 'dart:math';
import 'dart:ui';

import 'package:presenter/output/animations/animation_scene.dart';
import 'package:presenter/output/animations/drifting_piece.dart';

typedef Span = ({double from, double to});

abstract class DriftingScene extends AnimationScene {
  new({
    required int count,
    required Span speed,
    required Span size,
    required Span sway,
    required Span spin,
    this.isRising = false,
  }) : _pieces = _scatter(count, speed, size, sway, spin);

  static const _seed = 7;
  static const _variants = 420;

  final bool isRising;
  final List<DriftingPiece> _pieces;

  static List<DriftingPiece> _scatter(
    int count,
    Span speed,
    Span size,
    Span sway,
    Span spin,
  ) {
    final random = Random(_seed);
    double within(Span span) =>
        span.from + random.nextDouble() * (span.to - span.from);
    return List.unmodifiable([
      for (var index = 0; index < count; index++)
        DriftingPiece(
          x: (index + random.nextDouble()) / count,
          start: random.nextDouble(),
          speed: within(speed),
          size: within(size),
          sway: within(sway),
          spin: within(spin),
          phase: random.nextDouble() * 2 * pi,
          variant: random.nextInt(_variants),
        ),
    ]);
  }

  void paintPiece(Canvas canvas, DriftingPiece piece, double seconds);

  @override
  void paint(Canvas canvas, Size size, double seconds) {
    for (final piece in _pieces) {
      final position = piece.positionAt(seconds, isRising: isRising);
      if (position == null) continue;
      canvas
        ..save()
        ..translate(position.dx * size.width, position.dy * size.height)
        ..scale(piece.size * size.height);
      paintPiece(canvas, piece, seconds);
      canvas.restore();
    }
  }
}
