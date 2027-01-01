import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/add_verse_to_service.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/bible/verse_range.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class ChapterView extends ConsumerWidget {
  const new({required this.chapter, super.key});

  static const double _textWidth = 720;
  static const double _arrowSpace = 64;

  final BibleChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bible = ref.read(bibleProvider.notifier);
    final (selected, passage, opening) = ref.watch(
      bibleProvider.select(
        (state) => (state.selection, state.passage, state.openings),
      ),
    );
    final origin = chapter.toProjectable().origin;
    final liveRange = ref.watch(
      projectionProvider.select(
        (state) => state.liveContent?.origin == origin
            ? chapter.liveRangeIn(state.liveContent)
            : null,
      ),
    );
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
                liveRange: liveRange,
                passage: passage,
                focusedVerse: ref.watch(verseFocusProvider),
                onProject: bible.project,
                onAdd: (verse) =>
                    addVerseToService(context, ref, chapter, verse),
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
}
