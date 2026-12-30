import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/flame_paths.dart';
import 'package:presenter/design_system/svg_path.dart';

class LoadingFlame extends StatelessWidget {
  const new({required this.progress, super.key});

  static const double size = 220;

  final double progress;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(size),
    painter: _FlamePainter(progress),
  );
}

class _FlamePainter extends CustomPainter {
  const new(this.progress);

  static const _viewBox = Rect.fromLTWH(-8, 2, 88, 88);
  static final Path _flame = flamePaths
      .map(pathFromSvg)
      .fold(Path(), (flame, part) => flame..addPath(part, Offset.zero));

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = _flame.getBounds();
    final level = bounds.bottom - bounds.height * progress;
    canvas
      ..scale(size.width / _viewBox.width)
      ..translate(-_viewBox.left, -_viewBox.top);
    if (progress < 1) {
      canvas.drawPath(_flame, Paint()..color = AppColors.border);
    }
    canvas
      ..clipRect(
        Rect.fromLTRB(_viewBox.left, level, _viewBox.right, _viewBox.bottom),
      )
      ..drawPath(_flame, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.progress != progress;
}
