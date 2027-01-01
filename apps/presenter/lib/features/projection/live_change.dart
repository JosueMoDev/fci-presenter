import 'package:core/core.dart';

typedef LiveChange =
    ({ProjectableContent content, String fragmentId})? Function(
      ProjectableContent live,
      Fragment shown,
    );

ProjectionState? changedLive(
  ProjectionState projection,
  ContentOrigin origin,
  LiveChange change,
) {
  final ProjectionState(:liveContent, :liveFragment) = projection;
  if (liveContent == null || liveFragment == null) return null;
  if (liveContent.origin != origin) return null;
  final next = change(liveContent, liveFragment);
  if (next == null) return null;
  final changed = applyCommand(
    projection,
    Replace(content: next.content, fragmentId: next.fragmentId),
  );
  return changed == projection ? null : changed;
}
