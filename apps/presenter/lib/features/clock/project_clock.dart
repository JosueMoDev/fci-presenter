import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';

bool canProjectClock(WidgetRef ref) {
  final isLive = ref.watch(
    projectionProvider.select(
      (projection) => projection.liveContent?.origin == ServiceClock.origin,
    ),
  );
  final needsOutput = ref.watch(
    outputsProvider.select(
      (outputs) =>
          outputs.connected.isNotEmpty && !isProjectingSomewhere(outputs),
    ),
  );
  return !isLive || needsOutput;
}

Future<void> projectClock(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final clock = container.read(serviceClockProvider.notifier);
  if (await playEverywhere(context, clock.content)) clock.start();
}

Future<void> projectClockIn(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final clock = container.read(serviceClockProvider.notifier);
  if (await chooseAndProjectLatest(context, clock.content)) clock.start();
}
