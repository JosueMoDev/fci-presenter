import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class PanelCard extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.palette.panel,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(Spacing.panelRadius),
    ),
    child: child,
  );
}
