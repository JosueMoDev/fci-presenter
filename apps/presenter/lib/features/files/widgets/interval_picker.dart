import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/group_actions.dart';

class IntervalPicker extends ConsumerWidget {
  const new({required this.group, super.key});

  final ProjectableContent group;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('Pasar solas'),
      for (final interval in [null, ...SlideInterval.values])
        ChoiceButton(
          key: ValueKey('interval-${interval?.seconds ?? 0}'),
          label: interval == null ? 'No' : '${interval.seconds} s',
          isSelected: group.interval == interval,
          onPressed: () => changeInterval(ref, group, interval),
        ),
    ],
  );
}
