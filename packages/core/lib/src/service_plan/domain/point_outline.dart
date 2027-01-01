import 'package:core/src/service_plan/domain/pasted_lines.dart';
import 'package:core/src/service_plan/domain/sermon_point.dart';
import 'package:core/src/shared/new_id.dart';
import 'package:core/src/shared/styled_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'point_outline.freezed.dart';

typedef OutlinePlace = ({String id, int offset});

@Freezed(fromJson: false, toJson: false)
abstract class OutlineLine with _$OutlineLine {
  const factory({
    required String id,
    @Default(StyledText('')) StyledText text,
    @Default(false) bool isSubpoint,
  }) = _OutlineLine;
}

@Freezed(fromJson: false, toJson: false)
abstract class PointOutline with _$PointOutline {
  const factory(List<OutlineLine> lines) = _PointOutline;

  const new _();

  factory of(List<SermonPoint> points) => points.isEmpty
      ? PointOutline([OutlineLine(id: newId())])
      : PointOutline([
          for (final point in points) ...[
            OutlineLine(id: point.id, text: point.styled),
            for (final subpoint in point.subpoints)
              OutlineLine(id: newId(), text: subpoint, isSubpoint: true),
          ],
        ]);

  List<SermonPoint> get points {
    final points = <SermonPoint>[];
    for (final line in lines) {
      final text = line.text.trimmed;
      if (text.text.isEmpty) continue;
      if (line.isSubpoint && points.isNotEmpty) {
        final owner = points.removeLast();
        points.add(owner.copyWith(subpoints: [...owner.subpoints, text]));
      } else {
        points.add(
          SermonPoint(id: line.id, text: text.text, marks: text.marks),
        );
      }
    }
    return points;
  }

  int indexOf(String id) => lines.indexWhere((line) => line.id == id);

  int numberOf(int index) =>
      lines.take(index + 1).where((line) => !line.isSubpoint).length;

  int? pointAt(String id) {
    final index = indexOf(id);
    if (index < 0) return null;
    final written = PointOutline(lines.sublist(0, index + 1)).points.length;
    final total = points.length;
    if (total == 0) return null;
    return (written == 0 ? 1 : written).clamp(1, total) - 1;
  }

  PointOutline withText(String id, StyledText text) =>
      _changing(id, (line) => line.copyWith(text: text));

  PointOutline withLevel(String id, {required bool isSubpoint}) => _changing(
    id,
    (line) => line.copyWith(isSubpoint: isSubpoint && indexOf(id) > 0),
  );

  PointOutline _changing(
    String id,
    OutlineLine Function(OutlineLine line) change,
  ) => PointOutline(
    lines.map((line) => line.id == id ? change(line) : line).toList(),
  );

  (PointOutline, OutlinePlace) split(String id, int offset) {
    final index = indexOf(id);
    final line = lines[index];
    if (line.isSubpoint && line.text.isBlank) {
      return (withLevel(id, isSubpoint: false), (id: id, offset: 0));
    }
    final added = OutlineLine(
      id: newId(),
      text: line.text.part(offset),
      isSubpoint: line.isSubpoint,
    );
    final isAtEnd = offset == line.text.text.length;
    final place = isAtEnd && !line.isSubpoint ? _endOf(index) : index + 1;
    return (
      withText(id, line.text.part(0, offset))._inserting(place, [added]),
      (id: added.id, offset: 0),
    );
  }

  (PointOutline, OutlinePlace) joinedWithPrevious(String id) {
    final index = indexOf(id);
    if (index <= 0) return (this, (id: id, offset: 0));
    final previous = lines[index - 1];
    return (
      PointOutline([...lines]..removeAt(index))
          .withText(previous.id, previous.text.joinedWith(lines[index].text)),
      (id: previous.id, offset: previous.text.text.length),
    );
  }

  (PointOutline, OutlinePlace) pasted(
    String id,
    int start,
    int end,
    String written,
  ) {
    final texts = pastedLinesIn(written);
    final index = indexOf(id);
    final line = lines[index];
    final before = line.text.part(0, start);
    final after = line.text.part(end);
    if (texts.isEmpty) return (this, (id: id, offset: start));
    final added = [
      for (final pasted in texts)
        OutlineLine(
          id: newId(),
          text: StyledText(pasted.text),
          isSubpoint: pasted.isSubpoint,
        ),
    ];
    if (before.isBlank) {
      added.first = added.first.copyWith(
        id: id,
        isSubpoint: line.isSubpoint && index > 0,
      );
    }
    final last = added.last;
    added.last = last.copyWith(text: last.text.joinedWith(after));
    final others = [...lines]..removeAt(index);
    return (
      PointOutline([
        ...others.take(index),
        if (!before.isBlank) line.copyWith(text: before),
        ...added,
        ...others.skip(index),
      ]),
      (id: last.id, offset: last.text.text.length),
    );
  }

  PointOutline moved(String id, int step) {
    final index = indexOf(id);
    final end = _endOf(index);
    final block = lines.sublist(index, end);
    final rest = [...lines.take(index), ...lines.skip(end)];
    if (lines[index].isSubpoint) {
      final target = index + step;
      final isInside =
          target > 0 && target < lines.length && lines[target].isSubpoint;
      return isInside ? PointOutline(rest)._inserting(target, block) : this;
    }
    final starts = [
      for (final (place, line) in rest.indexed)
        if (!line.isSubpoint) place,
      rest.length,
    ];
    final target = starts.indexOf(index) + step;
    return target < 0 || target >= starts.length
        ? this
        : PointOutline(rest)._inserting(starts[target], block);
  }

  int _endOf(int index) {
    if (lines[index].isSubpoint) return index + 1;
    final next = lines.indexWhere((line) => !line.isSubpoint, index + 1);
    return next < 0 ? lines.length : next;
  }

  PointOutline _inserting(int place, List<OutlineLine> added) =>
      PointOutline([...lines]..insertAll(place, added));
}
