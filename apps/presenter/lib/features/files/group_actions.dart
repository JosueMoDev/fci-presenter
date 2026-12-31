import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

void changeInterval(
  WidgetRef ref,
  ProjectableContent group,
  SlideInterval? interval,
) {
  final changed = group.copyWith(interval: interval);
  updateGroup(ref, changed);
  ref.read(apartOutputsProvider.notifier).replace(changed);
}

void updateGroup(WidgetRef ref, ProjectableContent group) {
  final live = ref.read(projectionProvider);
  final liveId = live.liveFragment?.id;
  if (live.liveContent?.origin == group.origin && liveId != null) {
    ref.read(projectionProvider.notifier).replace(group, liveId);
  }
  ref.read(openContentProvider.notifier).open(group);
  unawaited(ref.read(servicePlanProvider.notifier).update(group));
}
