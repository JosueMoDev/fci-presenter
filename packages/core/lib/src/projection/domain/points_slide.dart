import 'package:core/src/shared/styled_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'points_slide.freezed.dart';

enum PointsMode { oneByOne, adding, together }

@Freezed(fromJson: false, toJson: false)
abstract class SlidePoint with _$SlidePoint {
  const factory({
    required int number,
    required StyledText text,
    @Default(<StyledText>[]) List<StyledText> subpoints,
    @Default(false) bool isPast,
  }) = _SlidePoint;
}

@Freezed(fromJson: false, toJson: false)
abstract class PointsSlide with _$PointsSlide {
  const factory({
    required PointsMode mode,
    required List<SlidePoint> points,
    @Default('') String topic,
  }) = _PointsSlide;

  const new _();

  static PointsSlide? tryFromJson(Object? json) => switch (json) {
    {
      'mode': final String mode,
      'topic': final String topic,
      'points': final List<Object?> points,
    } =>
      PointsSlide(
        mode: PointsMode.values.asNameMap()[mode] ?? PointsMode.adding,
        topic: topic,
        points: [
          for (final point in points)
            if (point case {
              'number': final int number,
              'subpoints': final List<Object?> subpoints,
            })
              SlidePoint(
                number: number,
                text: StyledText.fromJson(point['text']),
                subpoints: subpoints.map(StyledText.fromJson).toList(),
                isPast: point['isPast'] == true,
              ),
        ],
      ),
    _ => null,
  };

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'topic': topic,
    'points': [
      for (final point in points)
        {
          'number': point.number,
          'text': point.text.toJson(),
          'subpoints': [for (final text in point.subpoints) text.toJson()],
          'isPast': point.isPast,
        },
    ],
  };
}
