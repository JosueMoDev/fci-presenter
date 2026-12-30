import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/projection/domain/projection_command.dart';
import 'package:core/src/projection/domain/projection_state.dart';

ProjectionState applyCommand(
  ProjectionState state,
  ProjectionCommand command,
) => switch (command) {
  Project(:final content, :final fragmentId) => _project(
    state,
    content,
    fragmentId,
  ),
  Replace(:final content, :final fragmentId) => _project(
    state,
    content,
    fragmentId,
  ).copyWith(mode: state.mode),
  Next() => _moveBy(state, 1),
  Previous() => _moveBy(state, -1),
  SetMode(:final mode) => state.copyWith(mode: mode),
  Clear() => const ProjectionState(),
};

ProjectionState _project(
  ProjectionState state,
  ProjectableContent content,
  String fragmentId,
) {
  final index = content.fragments.indexWhere(
    (fragment) => fragment.id == fragmentId,
  );
  if (index < 0) return state;

  final ownContent = content.copyWith(
    fragments: List.unmodifiable(content.fragments),
  );
  return ProjectionState(
    liveContent: ownContent,
    liveFragment: ownContent.fragments[index],
  );
}

ProjectionState _moveBy(ProjectionState state, int step) {
  final content = state.liveContent;
  final liveFragment = state.liveFragment;
  if (content == null || liveFragment == null) return state;

  final target = content.fragments.indexOf(liveFragment) + step;
  if (target < 0 || target >= content.fragments.length) return state;

  return ProjectionState(
    liveContent: content,
    liveFragment: content.fragments[target],
  );
}
