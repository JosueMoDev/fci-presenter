import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'verse_id.freezed.dart';

final _pattern = RegExp(r'^([^/]+)/([A-Z0-9]{3})\.(\d+)\.(\d+)(?:-(\d+))?$');

@Freezed(toStringOverride: false)
abstract class VerseId with _$VerseId {
  const factory({
    required String versionId,
    required String bookId,
    required int chapter,
    required int verse,
    required int lastVerse,
  }) = _VerseId;

  const new _();

  static VerseId? tryParse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    final verse = int.parse(match.group(4) ?? '');
    return VerseId(
      versionId: match.group(1) ?? '',
      bookId: match.group(2) ?? '',
      chapter: int.parse(match.group(3) ?? ''),
      verse: verse,
      lastVerse: int.tryParse(match.group(5) ?? '') ?? verse,
    );
  }

  String get label => verse == lastVerse ? '$verse' : '$verse-$lastVerse';

  VerseId? joinedWith(VerseId other) {
    final isSameChapter =
        versionId == other.versionId &&
        bookId == other.bookId &&
        chapter == other.chapter;
    final isTouching =
        verse <= other.lastVerse + 1 && other.verse <= lastVerse + 1;
    if (!isSameChapter || !isTouching) return null;
    return copyWith(
      verse: min(verse, other.verse),
      lastVerse: max(lastVerse, other.lastVerse),
    );
  }

  @override
  String toString() => '$versionId/$bookId.$chapter.$label';
}
