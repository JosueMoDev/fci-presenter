import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

typedef ApartOutput = ({String outputName, ProjectionState projection});

final NotifierProvider<ApartOutputsNotifier, Map<String, ApartOutput>>
apartOutputsProvider = NotifierProvider(ApartOutputsNotifier.new);

ProjectionState watchOutput(WidgetRef ref, String outputId) =>
    ref.watch(
      apartOutputsProvider.select((apart) => apart[outputId]?.projection),
    ) ??
    ref.watch(projectionProvider);

extension ProjectingOutputs on OutputsState {
  List<Output> get projecting => [
    for (final output in connected)
      if (openIds.contains(output.id)) output,
  ];
}

class ApartOutputsNotifier extends Notifier<Map<String, ApartOutput>> {
  @override
  Map<String, ApartOutput> build() {
    ref.listen(outputsProvider, (_, outputs) => _releaseLost(outputs));
    return const {};
  }

  void project(String outputId, ProjectableContent content, Fragment fragment) {
    final output = ref
        .read(outputsProvider)
        .projecting
        .where((output) => output.id == outputId)
        .firstOrNull;
    if (output == null) return;
    state = {
      ...state,
      outputId: (
        outputName: output.name,
        projection: applyCommand(
          const ProjectionState(),
          Project(content: content, fragmentId: fragment.id),
        ),
      ),
    };
  }

  void replace(ProjectableContent content) {
    for (final MapEntry(key: id, value: apart) in state.entries) {
      final fragment = apart.projection.liveFragment;
      if (fragment == null) continue;
      if (apart.projection.liveContent?.origin != content.origin) continue;
      _apply(id, Replace(content: content, fragmentId: fragment.id));
    }
  }

  void changeInterval(ContentOrigin origin, SlideInterval? interval) {
    for (final MapEntry(key: id, value: apart) in state.entries) {
      final ProjectionState(:liveContent, :liveFragment) = apart.projection;
      if (liveFragment == null || liveContent?.origin != origin) continue;
      if (liveContent == null) continue;
      _apply(
        id,
        Replace(
          content: liveContent.copyWith(interval: interval),
          fragmentId: liveFragment.id,
        ),
      );
    }
  }

  void refresh(ProjectableContent content) {
    for (final MapEntry(key: id, value: apart) in state.entries) {
      final live = apart.projection.liveContent;
      final shown = apart.projection.liveFragment;
      if (shown == null || live?.origin != content.origin) continue;
      final refreshed = content.keeping(shown);
      if (refreshed == live) continue;
      _apply(id, Replace(content: refreshed, fragmentId: shown.id));
    }
  }

  void next(String outputId) => _apply(outputId, const Next());

  void previous(String outputId) => _apply(outputId, const Previous());

  void clear(String outputId) => _apply(outputId, const Clear());

  void release(String outputId) => state = {...state}..remove(outputId);

  void releaseAll() => state = const {};

  void _apply(String outputId, ProjectionCommand command) {
    final apart = state[outputId];
    if (apart == null) return;
    state = {
      ...state,
      outputId: (
        outputName: apart.outputName,
        projection: applyCommand(apart.projection, command),
      ),
    };
  }

  void _releaseLost(OutputsState outputs) {
    bool isKept(String outputId, ApartOutput apart) =>
        outputs.openIds.contains(outputId) &&
        outputs.connected.every(
          (output) => output.id != outputId || output.name == apart.outputName,
        );

    final kept = {
      for (final MapEntry(key: outputId, value: apart) in state.entries)
        if (isKept(outputId, apart)) outputId: apart,
    };
    if (kept.length != state.length) state = kept;
  }
}
