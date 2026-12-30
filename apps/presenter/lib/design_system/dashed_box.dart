import 'package:flutter/widgets.dart';

class DashedBox extends StatelessWidget {
  const new({
    required this.color,
    required this.radius,
    required this.child,
    super.key,
  });

  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _DashedBorderPainter(color, radius), child: child);
}

class _DashedBorderPainter extends CustomPainter {
  const new(this.color, this.radius);

  static const double _dash = 4;
  static const double _gap = 4;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final line in border.computeMetrics()) {
      for (var start = 0.0; start < line.length; start += _dash + _gap) {
        canvas.drawPath(line.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
