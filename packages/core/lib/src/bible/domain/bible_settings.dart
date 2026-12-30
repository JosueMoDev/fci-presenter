import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_settings.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class BibleSettings with _$BibleSettings {
  const factory({String? versionId}) = _BibleSettings;

  const new _();

  factory fromJson(Map<String, Object?> json) => switch (json) {
    {'versionId': final String? versionId} => BibleSettings(
      versionId: versionId,
    ),
    _ => throw const FormatException('Invalid Bible settings'),
  };

  Map<String, Object?> toJson() => {'versionId': versionId};
}
