import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/svg_path.dart';

class LineIcon extends StatelessWidget {
  const new(this.icon, {this.size, this.color, super.key});

  static const double _defaultSize = 24;

  final LineIcons icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? _defaultSize;
    return SizedBox.square(
      dimension: side,
      child: Center(
        child: CustomPaint(
          size: Size.square(side),
          painter: _LineIconPainter(
            icon,
            color ?? theme.color ?? const Color(0xFFFFFFFF),
          ),
        ),
      ),
    );
  }
}

class _LineIconPainter extends CustomPainter {
  const new(this.icon, this.color);

  static const double _viewBox = 24;
  static const double _strokeWidth = 1.3;
  static final Map<LineIcons, Path> _paths = {
    for (final icon in LineIcons.values) icon: pathFromSvg(icon.data),
  };

  final LineIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _paths[icon];
    if (path == null) return;
    canvas
      ..scale(size.width / _viewBox, size.height / _viewBox)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_LineIconPainter old) =>
      old.icon != icon || old.color != color;
}
