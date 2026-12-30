import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/chapter_header.dart';
import 'package:presenter/features/bible/widgets/chapter_view.dart';

class ChapterReader extends ConsumerWidget {
  const new({required this.chapter, super.key});

  static const double _arrowSize = 48;

  final BibleChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      const ChapterHeader(),
      Expanded(child: _pages(context, ref)),
    ],
  );

  Widget _pages(BuildContext context, WidgetRef ref) => Stack(
    fit: StackFit.expand,
    children: [
      SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(
          Spacing.medium,
          0,
          Spacing.medium,
          Spacing.medium,
        ),
        child: ChapterView(chapter: chapter),
      ),
      Positioned(
        left: Spacing.medium,
        bottom: Spacing.medium,
        child: _arrow(context, ref, -1, 'Capítulo anterior', LineIcons.left),
      ),
      Positioned(
        right: Spacing.medium,
        bottom: Spacing.medium,
        child: _arrow(context, ref, 1, 'Capítulo siguiente', LineIcons.right),
      ),
    ],
  );

  Widget _arrow(
    BuildContext context,
    WidgetRef ref,
    int step,
    String tooltip,
    LineIcons icon,
  ) {
    final bible = ref.read(bibleProvider.notifier);
    return IconButton(
      tooltip: tooltip,
      icon: LineIcon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(_arrowSize),
        backgroundColor: context.palette.raised,
        side: BorderSide(color: context.palette.border),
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
