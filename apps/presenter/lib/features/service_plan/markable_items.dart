import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

List<Markable> markableItems(
  BuildContext context,
  WidgetRef ref,
  ServiceSection section,
) {
  final items = ref.watch(servicePlanProvider).plan.itemsIn(section);
  return [
    for (final (index, item) in items.indexed)
      Markable(
        id: item.content.origin,
        onOpen: () => unawaited(openItem(context, item.content)),
        onProject: () => unawaited(
          playOrStop(
            context,
            item.content,
            stopsWhenLive: section != ServiceSection.files,
          ),
        ),
        onProjectTo: () => unawaited(chooseAndProject(context, item.content)),
        onRemove: () => unawaited(_askAndRemove(context, ref, item, index)),
        onMove: (step) {
          final target = index + step;
          if (target < 0 || target >= items.length) return;
          unawaited(
            ref.read(servicePlanProvider.notifier).move(section, index, target),
          );
        },
      ),
  ];
}

Future<void> _askAndRemove(
  BuildContext context,
  WidgetRef ref,
  ServiceItem item,
  int index,
) async {
  if (isLiveIn(ref.read(projectionProvider), item.content.origin)) {
    final isConfirmed = await askConfirmation(
      context,
      icon: LineIcons.trash,
      title: '¿Quitar "${item.content.title}"?',
      message: 'Está en vivo. Las pantallas quedarán solo con el fondo.',
      confirmLabel: 'Quitar',
    );
    if (!isConfirmed || !context.mounted) return;
  }
  removeItem(ref, item, index);
}
