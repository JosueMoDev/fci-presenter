import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermon_point.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class SermonPoint with _$SermonPoint {
  const factory({
    required String id,
    required String text,
    @Default('') String detail,
  }) = _SermonPoint;

  const new _();

  static List<SermonPoint> listFromJson(Object? json) => [
    if (json case final List<Object?> points)
      for (final point in points)
        if (point case {
          'id': final String id,
          'text': final String text,
          'detail': final String detail,
        })
          SermonPoint(id: id, text: text, detail: detail),
  ];

  Map<String, Object?> toJson() => {'id': id, 'text': text, 'detail': detail};
}
