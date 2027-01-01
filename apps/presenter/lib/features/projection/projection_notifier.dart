import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/live_change.dart';

final NotifierProvider<ProjectionNotifier, ProjectionState> projectionProvider =
    NotifierProvider(ProjectionNotifier.new);

class ProjectionNotifier extends Notifier<ProjectionState> {
  @override
  ProjectionState build() => const ProjectionState();

  void restore(ProjectionState saved) {
    if (state != const ProjectionState()) return;
    state = saved;
  }

  void project(ProjectableContent content, Fragment fragment) =>
      _apply(Project(content: content, fragmentId: fragment.id));

  void replace(ProjectableContent content, String fragmentId) =>
      _apply(Replace(content: content, fragmentId: fragmentId));

  void update(ContentOrigin origin, LiveChange change) {
    final next = changedLive(state, origin, change);
    if (next != null) state = next;
  }

  void next() => _apply(const Next());

  void previous() => _apply(const Previous());

  void clear() => _apply(const Clear());

  void toggleMode(ProjectionMode mode) =>
      _apply(SetMode(state.mode == mode ? ProjectionMode.normal : mode));

  void _apply(ProjectionCommand command) =>
      state = applyCommand(state, command);
}
