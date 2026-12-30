import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/features/settings/widgets/appearance_sample.dart';
import 'package:presenter/features/settings/widgets/setting_row.dart';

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
  Widget build(BuildContext context) => SettingRow(
    label: 'Solo cambia este panel. Lo que se proyecta queda igual.',
    children: [
      for (final MapEntry(key: appearance, value: label) in _labels.entries)
        ChoiceButton(
          label: label,
          sample: AppearanceSample(appearance),
          isSelected: appearance == chosen,
          onPressed: () => onChoose(appearance),
        ),
    ],
  );
}
