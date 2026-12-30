import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

class ChoiceButton extends StatelessWidget {
  const new({
    required this.label,
    required this.isSelected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: OutlinedButton(
      style: isSelected
          ? OutlinedButton.styleFrom(
              backgroundColor: context.palette.accent,
              foregroundColor: context.palette.onAccent,
            )
          : null,
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}
