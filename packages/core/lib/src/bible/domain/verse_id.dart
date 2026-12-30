import 'package:freezed_annotation/freezed_annotation.dart';

part 'verse_id.freezed.dart';

final _pattern = RegExp(r'^([^/]+)/([A-Z0-9]{3})\.(\d+)\.(\d+)$');

@Freezed(toStringOverride: false)
abstract class VerseId with _$VerseId {
  const factory({
    required String versionId,
    required String bookId,
    required int chapter,
    required int verse,
  }) = _VerseId;

  const new _();

  static VerseId? tryParse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    return VerseId(
      versionId: match.group(1) ?? '',
      bookId: match.group(2) ?? '',
      chapter: int.parse(match.group(3) ?? ''),
      verse: int.parse(match.group(4) ?? ''),
    );
  }

  @override
  String toString() => '$versionId/$bookId.$chapter.$verse';
}
