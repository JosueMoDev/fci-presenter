import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class OutputStatus extends StatelessWidget {
  const new({required this.isProjecting, super.key});

  static const double _dotSize = 8;

  final bool isProjecting;

  @override
  Widget build(BuildContext context) {
    final color = isProjecting
        ? context.palette.positive
        : context.palette.mutedText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.small,
      children: [
        SizedBox.square(
          dimension: _dotSize,
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
        Text(
          isProjecting ? 'Proyectando' : 'Sin proyectar',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
