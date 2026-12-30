import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/chapter_header.dart';
import 'package:presenter/features/bible/widgets/chapter_view.dart';
import 'package:presenter/features/bible/widgets/version_buttons.dart';

class ChapterReader extends ConsumerWidget {
  const new({required this.chapter, super.key});

  static const double _arrowSize = 48;

  final BibleChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      ChapterHeader(chapter: chapter),
      Expanded(child: _pages(ref)),
    ],
  );

  Widget _pages(WidgetRef ref) => Stack(
    fit: StackFit.expand,
    children: [
      SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(
          Spacing.medium,
          0,
          Spacing.medium,
          Spacing.medium * 3 + _arrowSize,
        ),
        child: ChapterView(chapter: chapter),
      ),
      Positioned(
        left: Spacing.medium,
        bottom: Spacing.medium,
        child: _arrow(ref, -1, 'Capítulo anterior', Icons.chevron_left),
      ),
      const Positioned(
        left: Spacing.medium * 2 + _arrowSize,
        right: Spacing.medium * 2 + _arrowSize,
        bottom: Spacing.medium,
        child: Center(
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.panel,
              borderRadius: BorderRadius.all(
                Radius.circular(Spacing.panelRadius),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(Spacing.small),
              child: VersionButtons(),
            ),
          ),
        ),
      ),
      Positioned(
        right: Spacing.medium,
        bottom: Spacing.medium,
        child: _arrow(ref, 1, 'Capítulo siguiente', Icons.chevron_right),
      ),
    ],
  );

  Widget _arrow(WidgetRef ref, int step, String tooltip, IconData icon) {
    final bible = ref.read(bibleProvider.notifier);
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(_arrowSize),
        backgroundColor: AppColors.raised,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
        ),
      ),
      onPressed: bible.neighborOf(chapter, step) == null
          ? null
          : () => unawaited(bible.openNeighbor(step)),
    );
  }
}
