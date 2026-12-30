import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

void clearScreen(WidgetRef ref) {
  final cleared =
      ref.read(projectionProvider).liveContent?.origin ??
      ref.read(openContentProvider)?.origin;
  ref.read(pendingLineNumberProvider.notifier).discard();
  ref.read(projectionProvider.notifier).clear();
  if (cleared == null) return;
  if (cleared.module != BibleChapter.module) {
    ref
        .read(workspaceProvider.notifier)
        .closeWhere((origin) => origin == cleared);
    return;
  }
  final chapter = ref.read(bibleProvider).chapter;
  if (chapter != null && chapter.isSameReadingAs(cleared)) {
    unawaited(ref.read(bibleProvider.notifier).returnToStart());
  }
}
