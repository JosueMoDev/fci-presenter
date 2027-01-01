import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/points_dialog.dart';

void changeSermon(WidgetRef ref, Sermon Function(Sermon sermon) edit) {
  final service = ref.read(servicePlanProvider.notifier);
  final sermon = ref.read(servicePlanProvider).plan.sermon;
  unawaited(service.writeSermon(edit(sermon)));
}

Fragment? fragmentOf(Sermon sermon, SermonPoint point) => sermon
    .pointsContent()
    .fragments
    .where((fragment) => fragment.id == sermon.fragmentIdOf(point.id))
    .firstOrNull;

List<Markable> markablePoints(BuildContext context, Sermon sermon) {
  final content = sermon.pointsContent();
  return [
    for (final point in sermon.points)
      if (fragmentOf(sermon, point) case final fragment?)
        Markable(
          id: point.id,
          onOpen: () => unawaited(showPoints(context, at: point.id)),
          onProject: () => unawaited(
            playOrStop(
              context,
              content,
              fragment: fragment,
              stopsWhenLive: true,
            ),
          ),
          onProjectTo: () =>
              unawaited(chooseAndProject(context, content, fragment: fragment)),
        ),
  ];
}
