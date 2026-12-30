import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/output/confetti_piece.dart';

class OutputConfetti extends StatefulWidget {
  const new({required this.isAnimated, super.key});

  final bool isAnimated;

  @override
  State<OutputConfetti> createState() => _OutputConfettiState();
}

class _OutputConfettiState extends State<OutputConfetti>
    with SingleTickerProviderStateMixin {
  static const double _stillSeconds = 30;

  final _seconds = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value =
        elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(OutputConfetti old) {
    super.didUpdateWidget(old);
    if (old.isAnimated != widget.isAnimated) _follow();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _follow() {
    _ticker.stop();
    if (widget.isAnimated) {
      _seconds.value = 0;
      _ticker.start();
    } else {
      _seconds.value = _stillSeconds;
    }
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ConfettiPainter(_seconds),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  new(this.seconds) : super(repaint: seconds);

  static const _seed = 7;
  static const _count = 110;
  static final List<ConfettiPiece> _pieces = _createPieces();

  static List<ConfettiPiece> _createPieces() {
    final random = Random(_seed);
    return List.unmodifiable([
      for (var index = 0; index < _count; index++) ConfettiPiece.random(random),
    ]);
  }

  final ValueNotifier<double> seconds;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint();
    for (final piece in _pieces) {
      final position = piece.positionAt(seconds.value);
      if (position == null) continue;
      canvas
        ..save()
        ..translate(position.dx * size.width, position.dy * size.height)
        ..rotate(piece.angleAt(seconds.value))
        ..scale(1, piece.flipAt(seconds.value));
      _drawPiece(canvas, piece, size.height, paint..color = piece.color);
      canvas.restore();
    }
  }

  void _drawPiece(
    Canvas canvas,
    ConfettiPiece piece,
    double height,
    Paint paint,
  ) {
    final side = piece.size * height;
    switch (piece.shape) {
      case ConfettiShape.strip:
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: side * 1.7, height: side),
          paint,
        );
      case ConfettiShape.square:
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: side, height: side),
          paint,
        );
      case ConfettiShape.circle:
        canvas.drawCircle(Offset.zero, side / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.seconds != seconds;
}
