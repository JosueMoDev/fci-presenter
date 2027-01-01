import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

final NotifierProvider<LastPointNotifier, String?> lastPointProvider =
    NotifierProvider(LastPointNotifier.new);

class LastPointNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref
      ..listen(projectionProvider, (_, projection) {
        state = _pointIn(projection) ?? state;
        _refreshLive();
      })
      ..listen(apartOutputsProvider, (_, _) => _refreshLive())
      ..listen(
        servicePlanProvider.select((state) => state.plan.sermon.points),
        (_, _) => _refreshLive(),
      );
    return _pointIn(ref.read(projectionProvider));
  }

  void _refreshLive() {
    final content = ref.read(servicePlanProvider).plan.sermon.pointsContent();
    if (content.fragments.isEmpty) return;
    ref.read(projectionProvider.notifier).refresh(content);
    ref.read(apartOutputsProvider.notifier).refresh(content);
  }

  String? _pointIn(ProjectionState projection) =>
      projection.liveContent?.origin == Sermon.pointsOrigin
      ? projection.liveFragment?.id
      : null;
}
