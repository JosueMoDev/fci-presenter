import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment_json.dart';
import 'package:core/src/projection/domain/occasion_animation.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/projection/domain/projection_mode.dart';
import 'package:core/src/projection/domain/projection_state.dart';
import 'package:core/src/projection/domain/slide_interval.dart';

Map<String, Object?> projectionStateToJson(ProjectionState state) => {
  'mode': state.mode.name,
  'liveFragmentId': state.liveFragment?.id,
  'liveContent': switch (state.liveContent) {
    null => null,
    final content => _contentToJson(content),
  },
};

ProjectionState projectionStateFromJson(Map<String, Object?> json) {
  final mode = _modeFromJson(json['mode']);
  final contentJson = json['liveContent'];
  if (contentJson == null) return ProjectionState(mode: mode);

  final content = _contentFromJson(contentJson);
  return ProjectionState(
    liveContent: content,
    liveFragment: content.fragments.firstWhere(
      (fragment) => fragment.id == json['liveFragmentId'],
      orElse: () => throw const FormatException('Unknown live fragment'),
    ),
    mode: mode,
  );
}

ProjectionMode _modeFromJson(Object? name) => ProjectionMode.values.firstWhere(
  (mode) => mode.name == name,
  orElse: () => throw const FormatException('Unknown projection mode'),
);

Map<String, Object?> _contentToJson(ProjectableContent content) => {
  'module': content.origin.module,
  'id': content.origin.id,
  'title': content.title,
  'fragments': content.fragments.map(fragmentToJson).toList(),
  'animation': content.animation?.name,
  'interval': ?content.interval?.seconds,
};

ProjectableContent _contentFromJson(Object json) => switch (json) {
  {
    'module': final String module,
    'id': final String id,
    'title': final String title,
    'fragments': final List<Object?> fragments,
  } =>
    ProjectableContent(
      origin: ContentOrigin(module: module, id: id),
      title: title,
      fragments: List.unmodifiable(fragments.map(fragmentFromJson)),
      animation: OccasionAnimation.values.asNameMap()[json['animation']],
      interval: SlideInterval.tryFromSeconds(json['interval']),
    ),
  _ => throw const FormatException('Invalid projectable content'),
};
