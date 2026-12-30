import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/settings/widgets/setting_row.dart';

class DefaultVersionPicker extends ConsumerWidget {
  const new({required this.chosenId, required this.onChoose, super.key});

  final String chosenId;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final versions = ref.watch(bibleProvider.select((state) => state.versions));
    final isPresent = versions.any((version) => version.id == chosenId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.small,
      children: [
        SettingRow(
          label: 'Versión por defecto',
          children: [
            for (final version in versions)
              ChoiceButton(
                key: ValueKey('default-version-${version.id}'),
                label: version.abbreviation,
                isSelected: version.id == chosenId,
                onPressed: () => onChoose(version.id),
              ),
          ],
        ),
        Text(
          isPresent
              ? 'La Biblia abre siempre en esta versión. '
                    'Lo que está en vivo no cambia.'
              : 'La versión $chosenId no está en esta computadora. '
                    'Se usa la siguiente disponible.',
          style: TextStyle(color: context.palette.mutedText, fontSize: 12),
        ),
      ],
    );
  }
}
