import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/load_passage.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

Future<void> projectItem(
  BuildContext context,
  ProjectableContent content,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final passage = passageOf(content.origin);
  if (passage == null) {
    _projectFirst(container, content);
    return;
  }
  final before = container.read(projectionProvider);
  switch (await loadPassage(container.read(bibleSourceProvider), passage)) {
    case Success(:final value):
      if (container.read(projectionProvider) != before) return;
      _projectFirst(container, value);
    case Failure(:final reason):
      _explain(messenger, reason);
  }
}

Future<void> openItem(BuildContext context, ProjectableContent content) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final passage = passageOf(content.origin);
  if (passage == null) {
    container.read(openContentProvider.notifier).open(content);
    return;
  }
  await container.read(bibleProvider.notifier).openVerse(passage);
  final failure = container.read(bibleProvider).failure;
  if (failure != null) _explain(messenger, failure);
}

void removeItem(WidgetRef ref, ServiceItem item, int index) {
  if (isLiveIn(ref.read(projectionProvider), item.content.origin)) {
    ref.read(projectionProvider.notifier).clear();
  }
  unawaited(
    ref.read(servicePlanProvider.notifier).removeAt(item.section, index),
  );
}

void _projectFirst(ProviderContainer container, ProjectableContent content) {
  final fragment = content.fragments.firstOrNull;
  if (fragment == null) return;
  container.read(projectionProvider.notifier).project(content, fragment);
}

void _explain(ScaffoldMessengerState messenger, BibleFailure failure) =>
    messenger.showSnackBar(SnackBar(content: Text(bibleFailureText(failure))));
