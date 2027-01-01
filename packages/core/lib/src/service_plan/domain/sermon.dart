import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/service_plan/domain/listed_texts.dart';
import 'package:core/src/service_plan/domain/sermon_point.dart';
import 'package:core/src/shared/new_id.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermon.freezed.dart';

@freezed
abstract class Sermon with _$Sermon {
  const factory({
    @Default('') String topic,
    @Default('') String preacher,
    @Default(<SermonPoint>[]) List<SermonPoint> points,
  }) = _Sermon;

  const new _();

  static const pointsOrigin = ContentOrigin(module: 'service', id: 'points');

  bool get hasCard => topic.trim().isNotEmpty || preacher.trim().isNotEmpty;

  bool get isEmpty => !hasCard && points.isEmpty;

  bool get isComplete => topic.trim().isNotEmpty && preacher.trim().isNotEmpty;

  Sermon withPointsFrom(String written) => copyWith(
    points: [
      ...points,
      for (final text in listedTextsIn(written))
        SermonPoint(id: newId(), text: text),
    ],
  );

  Sermon withPoint(SermonPoint changed) => changed.text.trim().isEmpty
      ? this
      : copyWith(
          points: [
            for (final point in points)
              if (point.id == changed.id) changed else point,
          ],
        );

  Sermon withoutPoint(String id) => copyWith(
    points: [
      for (final point in points)
        if (point.id != id) point,
    ],
  );

  Sermon withPointMoved(int from, int to) {
    final moved = [...points];
    final point = moved.removeAt(from);
    return copyWith(points: moved..insert(to, point));
  }

  ProjectableContent pointsContent() => ProjectableContent(
    origin: pointsOrigin,
    title: 'Puntos de la predicación',
    fragments: [
      for (final (index, point) in points.indexed)
        Fragment(
          id: point.id,
          text: point.text.trim(),
          citation: 'Punto ${index + 1}',
          attribution: point.detail.trim().isEmpty ? null : point.detail.trim(),
          layout: FragmentLayout.point,
        ),
    ],
  );

  ProjectableContent toProjectable() => ProjectableContent(
    origin: const ContentOrigin(module: 'service', id: 'sermon'),
    title: 'Tarjeta de la predicación',
    fragments: [
      Fragment(
        id: 'card',
        text: topic.trim(),
        attribution: preacher.trim(),
        layout: FragmentLayout.lowerCard,
      ),
    ],
  );
}
