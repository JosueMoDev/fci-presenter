import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

void addVerseToService(
  BuildContext context,
  WidgetRef ref,
  BibleChapter chapter,
  int verse,
) {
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
