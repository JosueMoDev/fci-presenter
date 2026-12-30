import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';

class SettingRow extends StatelessWidget {
  const new({required this.label, required this.children, super.key});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: Spacing.small,
    children: [
      Text(label, style: const TextStyle(color: AppColors.mutedText)),
      Wrap(
        spacing: Spacing.small,
        runSpacing: Spacing.small,
        children: children,
      ),
    ],
  );
}
