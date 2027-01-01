import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

final NotifierProvider<EditedPointNotifier, String?> editedPointProvider =
    NotifierProvider.autoDispose(EditedPointNotifier.new);

class EditedPointNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  String? get id => state;

  set id(String? id) => state = id;
}

void changeSermon(WidgetRef ref, Sermon Function(Sermon sermon) edit) {
  final service = ref.read(servicePlanProvider.notifier);
  final sermon = ref.read(servicePlanProvider).plan.sermon;
  unawaited(service.writeSermon(edit(sermon)));
}

bool isPointLive(ProjectionState projection, String id) =>
    projection.liveContent?.origin == Sermon.pointsOrigin &&
    projection.liveFragment?.id == id;

void removePoint(WidgetRef ref, String id) {
  if (isPointLive(ref.read(projectionProvider), id)) {
    ref.read(projectionProvider.notifier).clear();
  }
  changeSermon(ref, (sermon) => sermon.withoutPoint(id));
}

List<Markable> markablePoints(
  BuildContext context,
  WidgetRef ref,
  Sermon sermon,
) {
  final content = sermon.pointsContent();
  return [
    for (final (index, fragment) in content.fragments.indexed)
      Markable(
        id: fragment.id,
        onOpen: () => ref.read(editedPointProvider.notifier).id = fragment.id,
        onProject: () => unawaited(
          playOrStop(context, content, fragment: fragment, stopsWhenLive: true),
        ),
        onProjectTo: () =>
            unawaited(chooseAndProject(context, content, fragment: fragment)),
        onRemove: () => unawaited(_askAndRemove(context, ref, fragment)),
        onMove: (step) {
          final target = index + step;
          if (target < 0 || target >= content.fragments.length) return;
          changeSermon(ref, (sermon) => sermon.withPointMoved(index, target));
        },
      ),
  ];
}

Future<void> _askAndRemove(
  BuildContext context,
  WidgetRef ref,
  Fragment point,
) async {
  if (isPointLive(ref.read(projectionProvider), point.id)) {
    final isConfirmed = await askConfirmation(
      context,
      icon: LineIcons.trash,
      title: '¿Quitar "${point.text}"?',
      message: 'Está en vivo. Las pantallas quedarán solo con el fondo.',
      confirmLabel: 'Quitar',
    );
    if (!isConfirmed || !context.mounted) return;
  }
  removePoint(ref, point.id);
}
