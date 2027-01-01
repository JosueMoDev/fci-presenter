import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/load_passage.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/video/video_notifier.dart';

Future<bool> projectItem(
  BuildContext context,
  ProjectableContent content, {
  Fragment? fragment,
  bool releasesApart = false,
}) => _loadAndProject(
  context,
  content,
  wanted: fragment,
  stateOf: (container) => container.read(projectionProvider),
  project: (container, loaded, fragment) {
    container.read(projectionProvider.notifier).project(loaded, fragment);
    if (releasesApart) {
      container.read(apartOutputsProvider.notifier).releaseAll();
    }
  },
);

Future<bool> projectItemIn(
  BuildContext context,
  ProjectableContent content,
  String outputId, {
  Fragment? fragment,
}) => _loadAndProject(
  context,
  content,
  wanted: fragment,
  slideshow: outputId,
  stateOf: (container) =>
      container.read(apartOutputsProvider)[outputId]?.projection,
  project: (container, loaded, fragment) => container
      .read(apartOutputsProvider.notifier)
      .project(outputId, loaded, fragment),
);

Future<bool> _loadAndProject(
  BuildContext context,
  ProjectableContent content, {
  required ProjectionState? Function(ProviderContainer container) stateOf,
  required void Function(
    ProviderContainer container,
    ProjectableContent content,
    Fragment fragment,
  )
  project,
  Fragment? wanted,
  String slideshow = generalSlideshow,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  bool projectFirst(ProjectableContent loaded) {
    final fragment = wanted ?? loaded.fragments.firstOrNull;
    if (fragment == null) return false;
    project(container, loaded, fragment);
    return true;
  }

  final before = stateOf(container);
  if (content.fragments.firstOrNull?.picture case final picture?) {
    final canOpen = await _canOpen(container, picture);
    if (!canOpen) {
      _show(messenger, 'No se encuentra ${content.title}.');
      return false;
    }
    if (stateOf(container) != before) return false;
    projectFirst(content);
    container.read(slideshowProvider.notifier).start(slideshow);
    return true;
  }
  if (content.fragments.firstOrNull?.video case final file?) {
    final videos = container.read(videoProvider.notifier);
    if (!await videos.prepare(file)) {
      _show(messenger, 'No se puede abrir ${content.title}.');
      return false;
    }
    if (stateOf(container) != before) {
      videos.forget();
      return false;
    }
    final wasLive = container.read(videoProvider).file == file;
    projectFirst(content);
    if (wasLive) videos.restart();
    return true;
  }
  final passage = passageOf(content.origin);
  if (passage == null) return projectFirst(content);
  switch (await loadPassage(container.read(bibleSourceProvider), passage)) {
    case Success(:final value):
      return stateOf(container) == before && projectFirst(value);
    case Failure(:final reason):
      _explain(messenger, reason);
      return false;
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
  final origin = item.content.origin;
  final announcements = ref.read(announcementRepositoryProvider);
  final removal = ref
      .read(servicePlanProvider.notifier)
      .removeAt(item.section, index);
  unawaited(
    origin.module == Announcement.module
        ? _deleteAfter(removal, announcements, origin.id)
        : removal,
  );
}

Future<void> _deleteAfter(
  Future<void> removal,
  AnnouncementRepository announcements,
  String id,
) async {
  await removal;
  try {
    await announcements.delete(id);
  } on Exception {
    return;
  }
}

Future<bool> _canOpen(ProviderContainer container, Picture picture) async {
  final image = await container
      .read(pictureCacheProvider)
      .load(picture, isWanted: () => true);
  image?.dispose();
  return image != null;
}

void _explain(ScaffoldMessengerState messenger, BibleFailure failure) =>
    _show(messenger, bibleFailureText(failure));

void _show(ScaffoldMessengerState messenger, String text) =>
    messenger.showSnackBar(SnackBar(content: Text(text)));
