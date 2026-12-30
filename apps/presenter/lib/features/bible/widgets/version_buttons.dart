import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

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

  Future<void> _use(
    BuildContext context,
    WidgetRef ref,
    BibleVersion version,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final isLiveCurrent = await ref
        .read(bibleProvider.notifier)
        .useVersion(version);
    if (!context.mounted) return;
    final failure = ref.read(bibleProvider).failure;
    final isFailureShown =
        ref.read(workspaceProvider).section == LibrarySection.bible;
    final message = failure != null && !isFailureShown
        ? bibleFailureText(failure)
        : isLiveCurrent
        ? null
        : 'Ese versículo no está en ${version.abbreviation}. '
              'La pantalla sigue como estaba.';
    if (message == null) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _button(
    BuildContext context,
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
      onPressed: () => unawaited(_use(context, ref, version)),
      child: Text(version.abbreviation),
    ),
  );
}
