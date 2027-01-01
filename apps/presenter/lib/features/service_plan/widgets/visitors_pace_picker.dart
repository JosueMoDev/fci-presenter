import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/visitors_pace.dart';

class VisitorsPacePicker extends ConsumerWidget {
  const new({required this.passesAlone, super.key});

  final bool passesAlone;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('Pasar los textos'),
      for (final (isAutomatic, label) in const [
        (true, 'Automático'),
        (false, 'Manual'),
      ])
        ChoiceButton(
          key: ValueKey('visitors-pace-${isAutomatic ? 'auto' : 'manual'}'),
          label: label,
          isSelected: passesAlone == isAutomatic,
          onPressed: () => changeVisitorsPace(ref, passesAlone: isAutomatic),
        ),
    ],
  );
}
