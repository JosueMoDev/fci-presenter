import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/live_change.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

final Provider<void> livePointsFollowerProvider = Provider((ref) {
  void follow() => _updateLive(ref.read, Sermon.pointsOrigin, (live, shown) {
    final sermon = ref.read(servicePlanProvider).plan.sermon;
    final after = sermon.pointsAfter(live, shown);
    return after?.fragmentId == shown.id ? _keeping(after, shown) : null;
  });

  ref
    ..listen(projectionProvider, (_, _) => follow())
    ..listen(apartOutputsProvider, (_, _) => follow())
    ..listen(
      servicePlanProvider.select((state) => state.plan.sermon),
      (_, _) => follow(),
    );
});

void showSavedPoints(WidgetRef ref) => _updateLive(
  ref.read,
  Sermon.pointsOrigin,
  ref.read(servicePlanProvider).plan.sermon.pointsAfter,
);

void showCardDesign(WidgetRef ref, CardDesign design) => _updateLive(
  ref.read,
  Sermon.origin,
  (live, shown) => (
    content: live.copyWith(fragments: [shown.copyWith(design: design)]),
    fragmentId: shown.id,
  ),
);

({ProjectableContent content, String fragmentId})? _keeping(
  ({ProjectableContent content, String fragmentId})? after,
  Fragment shown,
) => after == null
    ? null
    : (content: after.content.keeping(shown), fragmentId: after.fragmentId);

void _updateLive(
  T Function<T>(ProviderListenable<T> provider) read,
  ContentOrigin origin,
  LiveChange change,
) {
  read(projectionProvider.notifier).update(origin, change);
  read(apartOutputsProvider.notifier).update(origin, change);
}
