import 'package:core/core.dart';

extension ChapterRanges on BibleChapter {
  bool hasSeveral(VerseId passage) =>
      verses
          .where((part) => passage.touches(part.verse, part.lastVerse))
          .length >
      1;

  VerseId? liveRangeIn(ProjectableContent? live) {
    if (live == null || !isSameReadingAs(live.origin)) return null;
    final parts = live.fragments
        .map(BibleChapter.verseOf)
        .nonNulls
        .map((number) => verseWith(number) ?? _single(number));
    if (parts.length < 2) return null;
    final range = VerseId.ofVerses(
      versionId: version.id,
      bookId: book.id,
      chapter: number,
      verses: [
        for (final part in parts)
          for (var verse = part.verse; verse <= part.lastVerse; verse++) verse,
      ],
    );
    final isWhole =
        range != null &&
        verses.every((part) => range.touches(part.verse, part.lastVerse));
    return isWhole ? null : range;
  }

  VerseText _single(int number) =>
      VerseText(verse: number, label: '$number', text: '');
}
