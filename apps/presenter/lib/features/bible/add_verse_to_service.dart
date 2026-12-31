import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/service_plan/add_to_service.dart';

void addVerseToService(
  BuildContext context,
  WidgetRef ref,
  BibleChapter chapter,
  int verse,
) {
  final reference = chapter.serviceReference(verse);
  if (reference == null) return;
  ref.read(bibleProvider.notifier).select(verse);
  addToService(context, reference);
}
