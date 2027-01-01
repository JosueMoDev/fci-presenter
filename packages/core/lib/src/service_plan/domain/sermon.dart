import 'package:core/src/projection/domain/card_design.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/points_slide.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/service_plan/domain/preacher_title.dart';
import 'package:core/src/service_plan/domain/sermon_point.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermon.freezed.dart';

@freezed
abstract class Sermon with _$Sermon {
  const factory({
    @Default('') String topic,
    @Default('') String preacher,
    PreacherTitle? title,
    @Default(CardDesign.classic) CardDesign design,
    @Default(PointsMode.adding) PointsMode pointsMode,
    @Default(<SermonPoint>[]) List<SermonPoint> points,
  }) = _Sermon;

  const new _();

  static const origin = ContentOrigin(module: 'service', id: 'sermon');
  static const pointsOrigin = ContentOrigin(module: 'service', id: 'points');
  static const _allPointsId = 'all-points';

  bool get hasCard => topic.trim().isNotEmpty || preacher.trim().isNotEmpty;

  bool get isEmpty => !hasCard && points.isEmpty;

  bool get isComplete => topic.trim().isNotEmpty && preacher.trim().isNotEmpty;

  PreacherTitle? get shownTitle =>
      title ?? (preacher.trim().isEmpty ? PreacherTitle.brother : null);

  String get fullPreacher =>
      preacher.trim().isEmpty ? '' : [?title?.label, preacher.trim()].join(' ');

  Sermon withPreacher(String name) =>
      copyWith(preacher: name, title: shownTitle);

  String fragmentIdOf(String pointId) =>
      pointsMode == PointsMode.together ? _allPointsId : pointId;

  ProjectableContent pointsContent() => ProjectableContent(
    origin: pointsOrigin,
    title: 'Puntos de la predicación',
    fragments: [
      if (pointsMode != PointsMode.together)
        for (final (index, point) in points.indexed) _fragmentOf(index, point)
      else if (points.isNotEmpty)
        Fragment(
          id: _allPointsId,
          text: points.map((point) => point.text.trim()).join('\n'),
          layout: FragmentLayout.point,
          points: _slide(0, points.length),
        ),
    ],
  );

  ({ProjectableContent content, String fragmentId})? pointsAfter(
    ProjectableContent live,
    Fragment shown,
  ) {
    final content = pointsContent();
    final fragments = content.fragments;
    if (fragments.isEmpty) return null;
    final isSame = fragments.any((fragment) => fragment.id == shown.id);
    if (isSame) return (content: content, fragmentId: shown.id);
    if (pointsMode == PointsMode.together) {
      return (content: content, fragmentId: _allPointsId);
    }
    if (shown.id == _allPointsId) {
      return (content: content, fragmentId: fragments.first.id);
    }
    final place = live.fragments.indexWhere((it) => it.id == shown.id);
    return (
      content: content.copyWith(
        fragments: [...fragments]
          ..insert(place.clamp(0, fragments.length), shown),
      ),
      fragmentId: shown.id,
    );
  }

  Fragment _fragmentOf(int index, SermonPoint point) => Fragment(
    id: point.id,
    text: point.text.trim(),
    citation: 'Punto ${index + 1}',
    layout: FragmentLayout.point,
    points: _slide(pointsMode == PointsMode.oneByOne ? index : 0, index + 1),
  );

  PointsSlide _slide(int start, int end) => PointsSlide(
    mode: pointsMode,
    topic: topic.trim(),
    points: [
      for (var index = start; index < end; index++)
        SlidePoint(
          number: index + 1,
          text: points[index].styled.trimmed,
          subpoints: points[index].subpoints,
          isPast: pointsMode == PointsMode.adding && index < end - 1,
        ),
    ],
  );

  ProjectableContent toProjectable() => ProjectableContent(
    origin: origin,
    title: 'Tarjeta de la predicación',
    fragments: [
      Fragment(
        id: 'card',
        text: topic.trim(),
        attribution: fullPreacher,
        layout: FragmentLayout.lowerCard,
        design: design,
      ),
    ],
  );
}
