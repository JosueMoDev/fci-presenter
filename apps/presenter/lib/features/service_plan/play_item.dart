import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/widgets/project_to_dialog.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';

bool isProjectingSomewhere(OutputsState outputs) =>
    outputs.projecting.isNotEmpty;

bool canStop(
  ProjectionState projection,
  OutputsState outputs,
  ProjectableContent content, {
  Fragment? fragment,
  bool stopsWhenLive = false,
}) => stopsWhenLive
    ? isRowLive(projection, content, fragment)
    : isProjectingSomewhere(outputs) &&
          isShownIn(projection, content, fragment);

Future<void> playOrStop(
  BuildContext context,
  ProjectableContent content, {
  Fragment? fragment,
  bool stopsWhenLive = false,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final isStoppable = canStop(
    container.read(projectionProvider),
    container.read(outputsProvider),
    content,
    fragment: fragment,
    stopsWhenLive: stopsWhenLive,
  );
  if (isStoppable) return container.read(projectionProvider.notifier).clear();
  await playEverywhere(context, () => content, fragment: fragment);
  final opens =
      content.origin.module == ServiceFile.module &&
      !ServiceFile.isVideo(content) &&
      isLiveIn(container.read(projectionProvider), content.origin);
  if (opens && context.mounted) await openItem(context, content);
}

Future<bool> playEverywhere(
  BuildContext context,
  ProjectableContent Function() latest, {
  Fragment? fragment,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final outputs = container.read(outputsProvider);
  if (isProjectingSomewhere(outputs) || outputs.busyIds.isNotEmpty) {
    return await projectItem(context, latest(), fragment: fragment);
  }
  if (outputs.connected.isEmpty) {
    final messenger = ScaffoldMessenger.of(context);
    final hasProjected = await projectItem(
      context,
      latest(),
      fragment: fragment,
    );
    if (hasProjected) _tellNoOutputs(messenger);
    return hasProjected;
  }
  final target = await askWhereToTurnOn(context, title: latest().title);
  if (target == null || !context.mounted) return false;
  final content = latest();
  if (!_showAgain(container, content, fragment) &&
      !await projectItem(context, content, fragment: fragment)) {
    return false;
  }
  await _turnOn(container, target);
  return true;
}

bool _showAgain(
  ProviderContainer container,
  ProjectableContent content,
  Fragment? wanted,
) {
  final projection = container.read(projectionProvider);
  final live = projection.liveContent;
  final fragment = projection.liveFragment;
  if (live == null ||
      fragment == null ||
      !isShownIn(projection, content, wanted)) {
    return false;
  }
  container.read(projectionProvider.notifier).project(live, fragment);
  container.read(slideshowProvider.notifier).start();
  return true;
}

Future<void> _turnOn(
  ProviderContainer container,
  ProjectionTarget target,
) async {
  final outputs = container.read(outputsProvider);
  await Future.wait([
    for (final output in outputs.connected)
      if (target.outputId == null || target.outputId == output.id)
        if (!outputs.openIds.contains(output.id))
          container.read(outputsProvider.notifier).toggle(output),
  ]);
}

void _tellNoOutputs(ScaffoldMessengerState messenger) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    const SnackBar(
      content: Text('No hay pantallas conectadas. Queda listo en el panel.'),
    ),
  );
