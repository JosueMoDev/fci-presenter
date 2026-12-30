import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class ChapterView extends ConsumerWidget {
  const new({required this.chapter, super.key});

  static const double _textWidth = 720;
  static const double _arrowSpace = 64;

  final BibleChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bible = ref.read(bibleProvider.notifier);
    final (selected, opening) = ref.watch(
      bibleProvider.select((state) => (state.selection, state.openings)),
    );
    final origin = chapter.toProjectable().origin;
    final liveFragment = ref.watch(
      projectionProvider.select(
        (state) =>
            state.liveContent?.origin == origin ? state.liveFragment?.id : null,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.small,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _arrowSpace),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _textWidth),
              child: ChapterText(
                chapter: chapter,
                opening: opening,
                selection: selected,
                liveFragmentId: liveFragment,
                onProject: bible.project,
                onAdd: (verse) => _addToService(context, ref, verse),
              ),
            ),
          ),
        ),
        if (chapter.version.copyright.isNotEmpty)
          Text(
            chapter.version.copyright,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.palette.mutedText, fontSize: 12),
          ),
      ],
    );
  }

  void _addToService(BuildContext context, WidgetRef ref, int verse) {
    final reference = chapter.serviceReference(verse);
    if (reference == null) return;
    ref.read(bibleProvider.notifier).select(verse);
    unawaited(ref.read(servicePlanProvider.notifier).add(reference));
    final holder = ref.read(servicePlanProvider).plan.holderOf(reference);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            holder == null
                ? 'No se pudo agregar al servicio.'
                : 'En Mi servicio: ${holder.title}',
          ),
        ),
      );
  }
}
