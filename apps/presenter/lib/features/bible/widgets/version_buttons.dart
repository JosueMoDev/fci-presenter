import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';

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
          _button(ref, version, isCurrent: version == current),
      ],
    );
  }

  Widget _button(
    WidgetRef ref,
    BibleVersion version, {
    required bool isCurrent,
  }) => Tooltip(
    message: version.title,
    child: OutlinedButton(
      key: ValueKey('version-${version.id}'),
      style: isCurrent
          ? OutlinedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onAccent,
            )
          : null,
      onPressed: () =>
          unawaited(ref.read(bibleProvider.notifier).useVersion(version)),
      child: Text(version.abbreviation),
    ),
  );
}
