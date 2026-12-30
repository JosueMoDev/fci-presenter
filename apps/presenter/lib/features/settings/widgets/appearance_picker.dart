import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';

class AppearancePicker extends StatelessWidget {
  const new({required this.chosen, required this.onChoose, super.key});

  static const Map<Appearance, String> _labels = {
    Appearance.system: 'Sistema',
    Appearance.light: 'Claro',
    Appearance.dark: 'Oscuro',
  };

  final Appearance chosen;
  final ValueChanged<Appearance> onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Spacing.small,
    children: [
      Wrap(
        spacing: Spacing.small,
        runSpacing: Spacing.small,
        children: [
          for (final MapEntry(key: appearance, value: label) in _labels.entries)
            ChoiceButton(
              label: label,
              isSelected: appearance == chosen,
              onPressed: () => onChoose(appearance),
            ),
        ],
      ),
      Text(
        'Solo cambia este panel. Lo que se proyecta queda igual.',
        style: TextStyle(color: context.palette.mutedText, fontSize: 12),
      ),
    ],
  );
}
