import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

void startWithWelcome(ProviderContainer container) {
  final live = container.read(projectionProvider).liveContent?.origin;
  final content = welcomeContent(
    container.read(servicePlanProvider).plan.welcome,
  );
  final fragment = content.fragments.first;
  final projection = container.read(projectionProvider.notifier);
  if (live == null) projection.project(content, fragment);
  if (live == welcomeOrigin) projection.replace(content, fragment.id);
}

bool hasUnfinishedService(ProviderContainer container) {
  final live = container.read(projectionProvider).liveContent?.origin;
  return !container.read(servicePlanProvider).plan.isEmpty ||
      (live != null && live != welcomeOrigin);
}

bool isLiveIn(ProjectionState state, ContentOrigin origin) {
  final live = state.liveContent;
  final fragment = state.liveFragment;
  if (live == null || fragment == null) return false;
  final passage = passageOf(origin);
  if (passage == null) return live.origin == origin;
  final verse = BibleChapter.verseOf(fragment);
  return live.origin.module == origin.module &&
      live.origin.id.split('/').last ==
          '${passage.bookId}.${passage.chapter}' &&
      verse != null &&
      passage.covers(verse);
}

bool isRowLive(
  ProjectionState state,
  ProjectableContent content,
  Fragment? fragment,
) =>
    isLiveIn(state, content.origin) &&
    (fragment == null || fragment.id == state.liveFragment?.id);

bool isShownIn(
  ProjectionState state,
  ProjectableContent content, [
  Fragment? fragment,
]) =>
    isLiveIn(state, content.origin) &&
    (fragment == null || fragment == state.liveFragment) &&
    (passageOf(content.origin) != null ||
        content.fragments.contains(state.liveFragment));

VerseId? passageOf(ContentOrigin origin) =>
    origin.module == BibleChapter.module ? VerseId.tryParse(origin.id) : null;
