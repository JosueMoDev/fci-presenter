import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

final Provider<bool> isVerseReadyProvider = Provider((ref) {
  if (ref.watch(verseFocusProvider) == null) return false;
  final isVisible =
      ref.watch(openContentProvider)?.origin.module == BibleChapter.module;
  final chapter = ref.watch(bibleProvider.select((state) => state.chapter));
  final live = ref.watch(
    projectionProvider.select((state) => state.liveContent?.origin),
  );
  return isVisible &&
      chapter != null &&
      (live == null || !chapter.isSameReadingAs(live));
});
