import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class IconTile extends StatelessWidget {
  const new(this.icon, {required this.size, super.key});

  static const double _iconSize = 24;

  final LineIcons icon;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.accentSurface,
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      child: Center(
        child: LineIcon(icon, size: _iconSize, color: context.palette.accent),
      ),
    ),
  );
}
