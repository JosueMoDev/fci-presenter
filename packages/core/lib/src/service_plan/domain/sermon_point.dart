import 'package:core/src/shared/styled_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermon_point.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class SermonPoint with _$SermonPoint {
  const factory({
    required String id,
    required String text,
    @Default(<TextMark>[]) List<TextMark> marks,
    @Default(<StyledText>[]) List<StyledText> subpoints,
  }) = _SermonPoint;

  const new _();

  static List<SermonPoint> listFromJson(Object? json) => [
    if (json case final List<Object?> points)
      for (final point in points)
        if (point case {'id': final String id, 'text': final String text})
          SermonPoint(
            id: id,
            text: text,
            marks: StyledText.marksFromJson(point['marks'], text.length),
            subpoints: [
              if (point['detail'] case final String detail
                  when detail.trim().isNotEmpty)
                StyledText(detail.trim()),
              if (point['subpoints'] case final List<Object?> subpoints)
                ...subpoints.map(StyledText.fromJson),
            ],
          ),
  ];

  StyledText get styled => StyledText(text, marks: marks);

  Map<String, Object?> toJson() => {
    'id': id,
    ...styled.toJson(),
    if (subpoints.isNotEmpty)
      'subpoints': [for (final subpoint in subpoints) subpoint.toJson()],
  };
}
