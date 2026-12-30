import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/use_bible_version.dart';

class VersionButtons extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (versions, current) = ref.watch(
      bibleProvider.select((state) => (state.versions, state.version)),
    );
    return Wrap(
      spacing: Spacing.small,
      runSpacing: Spacing.small,
      children: [
        for (final version in versions)
          _button(context, ref, version, isCurrent: version == current),
      ],
    );
  }

  Widget _button(
    BuildContext context,
    WidgetRef ref,
    BibleVersion version, {
    required bool isCurrent,
  }) => Tooltip(
    message: version.title,
    child: ChoiceButton(
      key: ValueKey('version-${version.id}'),
      label: version.abbreviation,
      isSelected: isCurrent,
      onPressed: () => unawaited(useBibleVersion(context, ref, version)),
    ),
  );
}
