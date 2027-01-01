import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class BackgroundSwatch extends StatelessWidget {
  const new({
    required this.tooltip,
    required this.isSelected,
    required this.onTap,
    this.gradient,
    this.child,
    super.key,
  });

  static const _size = Size(56, 38);
  static const double _border = 2;

  final String tooltip;
  final bool isSelected;
  final VoidCallback onTap;
  final Gradient? gradient;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      child: Container(
        width: _size.width,
        height: _size.height,
        padding: const EdgeInsets.all(_border),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(Spacing.small),
          border: Border.all(
            width: _border,
            color: isSelected ? context.palette.accent : context.palette.border,
          ),
        ),
        child:
            child ??
            (isSelected
                ? const LineIcon(LineIcons.check, size: 18, color: Colors.white)
                : null),
      ),
    ),
  );
}
