import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

void changeVisitorsPace(WidgetRef ref, {required bool passesAlone}) {
  final current = ref.read(servicePlanProvider).plan.visitors;
  if (current.passesAlone == passesAlone) return;
  final visitors = current.copyWith(passesAlone: passesAlone);
  unawaited(ref.read(servicePlanProvider.notifier).writeVisitors(visitors));

  final slideshow = ref.read(slideshowProvider.notifier);
  final ProjectionState(:liveContent, :liveFragment) = ref.read(
    projectionProvider,
  );
  if (liveContent != null &&
      liveFragment != null &&
      liveContent.origin == Visitors.origin) {
    ref
        .read(projectionProvider.notifier)
        .replace(
          liveContent.copyWith(interval: visitors.interval),
          liveFragment.id,
        );
    slideshow.start();
  }

  ref
      .read(apartOutputsProvider.notifier)
      .changeInterval(Visitors.origin, visitors.interval);
  for (final MapEntry(key: id, value: apart)
      in ref.read(apartOutputsProvider).entries) {
    if (apart.projection.liveContent?.origin == Visitors.origin) {
      slideshow.start(id);
    }
  }
}
