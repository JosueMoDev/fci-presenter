import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/book_picker.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

const readingLabel = 'Usar como lectura';
const verseLabel = 'Agregar';

Future<void> choosePassage(
  BuildContext context, {
  required String confirmLabel,
  required ValueChanged<ProjectableContent> onChosen,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await container.read(bibleProvider.notifier).ready;
  if (!context.mounted) return;
  final bible = container.read(bibleProvider);
  if (bible.version == null || bible.books.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bibleFailureText(bible.failure ?? BibleFailure.unavailable),
        ),
      ),
    );
    return;
  }
  final chosen = await showPassagePicker(context, confirmLabel: confirmLabel);
  if (chosen != null) onChosen(chosen);
}

Future<void>? choosePassageFor(BuildContext context, ServiceStep step) {
  final service = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(servicePlanProvider.notifier);
  return switch (step) {
    ServiceStep.reading => choosePassage(
      context,
      confirmLabel: readingLabel,
      onChosen: (chosen) => unawaited(service.useAsReading(chosen)),
    ),
    ServiceStep.sermon => choosePassage(
      context,
      confirmLabel: verseLabel,
      onChosen: (chosen) => unawaited(service.add(chosen)),
    ),
    ServiceStep.welcome ||
    ServiceStep.music ||
    ServiceStep.announcements ||
    ServiceStep.files => null,
  };
}
