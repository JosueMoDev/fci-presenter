import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

class ClockRulerPainter extends CustomPainter {
  const new({
    required this.minutes,
    required this.active,
    required this.muted,
    required this.labelStyle,
  });

  static const int _labelStep = 5;
  static const double _fontSize = 11;
  static const double _tickTop = 20;
  static const double _tickBottom = 46;
  static const double _tickWidth = 2.5;
  static const double _pointerTop = 50;
  static const double _pointerBottom = 59;
  static const double _pointerHalf = 7;

  final double minutes;
  final Color active;
  final Color muted;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    double positionOf(double minute) =>
        size.width * minute / ServiceClock.maxMinutes;

    final tick = Paint()
      ..strokeWidth = _tickWidth
      ..strokeCap = StrokeCap.round;
    for (var minute = 0; minute <= ServiceClock.maxMinutes; minute++) {
      final x = positionOf(minute.toDouble());
      final color = minute <= minutes ? active : muted;
      canvas.drawLine(
        Offset(x, _tickTop),
        Offset(x, _tickBottom),
        tick..color = color,
      );
      if (minute % _labelStep == 0) _label(canvas, '$minute', x, color);
    }
    final x = positionOf(minutes);
    canvas.drawPath(
      Path()
        ..moveTo(x, _pointerTop)
        ..lineTo(x + _pointerHalf, _pointerBottom)
        ..lineTo(x - _pointerHalf, _pointerBottom)
        ..close(),
      Paint()..color = active,
    );
  }

  void _label(Canvas canvas, String text, double x, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(
          fontSize: _fontSize,
          height: 1.2,
          fontWeight: FontWeight.w500,
          color: color.withValues(alpha: color == active ? 1 : 0.7),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, Offset(x - painter.width / 2, 0))
      ..dispose();
  }

  @override
  bool shouldRepaint(ClockRulerPainter old) =>
      old.minutes != minutes ||
      old.active != active ||
      old.muted != muted ||
      old.labelStyle != labelStyle;
}
