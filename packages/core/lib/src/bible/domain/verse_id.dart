import 'package:freezed_annotation/freezed_annotation.dart';

part 'verse_id.freezed.dart';

final _pattern = RegExp(
  r'^([^/]+)/([A-Z0-9]{3})\.(\d+)\.(\d+(?:-\d+)?(?:,\d+(?:-\d+)?)*)$',
);

@Freezed(toStringOverride: false)
abstract class VerseId with _$VerseId {
  const factory({
    required String versionId,
    required String bookId,
    required int chapter,
    required int verse,
    required int lastVerse,
    @Default(<int>{}) Set<int> skipped,
  }) = _VerseId;

  const new _();

  static VerseId? ofVerses({
    required String versionId,
    required String bookId,
    required int chapter,
    required Iterable<int> verses,
  }) {
    final chosen = verses.toSet();
    if (chosen.isEmpty) return null;
    final sorted = chosen.toList()..sort();
    return VerseId(
      versionId: versionId,
      bookId: bookId,
      chapter: chapter,
      verse: sorted.first,
      lastVerse: sorted.last,
      skipped: {
        for (var verse = sorted.first; verse < sorted.last; verse++)
          if (!chosen.contains(verse)) verse,
      },
    );
  }

  static VerseId? tryParse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    return ofVerses(
      versionId: match.group(1) ?? '',
      bookId: match.group(2) ?? '',
      chapter: int.parse(match.group(3) ?? ''),
      verses: (match.group(4) ?? '').split(',').expand(_numbersIn),
    );
  }

  static Iterable<int> _numbersIn(String range) {
    final ends = range.split('-').map(int.parse);
    return [for (var verse = ends.first; verse <= ends.last; verse++) verse];
  }

  Iterable<int> get verses => [
    for (var verse = this.verse; verse <= lastVerse; verse++)
      if (!skipped.contains(verse)) verse,
  ];

  String get label {
    final ranges = <(int, int)>[];
    for (final verse in verses) {
      if (ranges.isNotEmpty && ranges.last.$2 == verse - 1) {
        ranges.last = (ranges.last.$1, verse);
      } else {
        ranges.add((verse, verse));
      }
    }
    return ranges
        .map((range) => range.$1 == range.$2 ? '${range.$1}' : _join(range))
        .join(',');
  }

  static String _join((int, int) range) => '${range.$1}-${range.$2}';

  bool covers(int verse) =>
      verse >= this.verse && verse <= lastVerse && !skipped.contains(verse);

  bool touches(int first, int last) =>
      verses.any((verse) => verse >= first && verse <= last);

  VerseId? joinedWith(VerseId other) {
    final isSameChapter =
        versionId == other.versionId &&
        bookId == other.bookId &&
        chapter == other.chapter;
    final isTouching =
        verse <= other.lastVerse + 1 && other.verse <= lastVerse + 1;
    if (!isSameChapter || !isTouching) return null;
    return ofVerses(
      versionId: versionId,
      bookId: bookId,
      chapter: chapter,
      verses: [...verses, ...other.verses],
    );
  }

  @override
  String toString() => '$versionId/$bookId.$chapter.$label';
}
