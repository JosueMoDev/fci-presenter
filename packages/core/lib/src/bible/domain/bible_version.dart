import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_version.freezed.dart';

@freezed
abstract class BibleVersion with _$BibleVersion {
  const factory({
    required String id,
    required String abbreviation,
    required String title,
    @Default('') String publisher,
    @Default('') String copyright,
  }) = _BibleVersion;

  static const defaultId = 'RVR1960';
}
