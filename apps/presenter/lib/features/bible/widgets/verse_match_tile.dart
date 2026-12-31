import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/skipped_by_tab.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';

class VerseMatchTile extends ConsumerWidget {
  const new({required this.match, super.key});

  final VerseMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bible = ref.read(bibleProvider.notifier);
    return SkippedByTab(
      builder: (focusNode) => ListTile(
        focusNode: focusNode,
        contentPadding: const EdgeInsets.only(left: Spacing.small),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
        ),
        title: Text(match.citation),
        titleTextStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: context.palette.accent),
        subtitle: Text(
          match.verse.text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Proyectar este versículo',
          icon: const LineIcon(LineIcons.live, size: 20),
          onPressed: () => unawaited(bible.projectMatch(match)),
        ),
        onTap: () => unawaited(bible.openMatch(match)),
      ),
    );
  }
}
