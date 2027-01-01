import 'package:core/src/bible/domain/bible_book.dart';
import 'package:core/src/bible/domain/spanish_books.dart';
import 'package:core/src/shared/search_text.dart';

typedef WrittenCitation = ({
  BibleBook book,
  int chapter,
  int firstVerse,
  int lastVerse,
});

const _maxBookWords = 4;
final _numbers = RegExp(
  r'(?<![\d:.])(\d{1,3})\s?[:.]\s?(\d{1,3})(?:\s?[-–—]\s?(\d{1,3}))?(?![\d:])',
);
final _ending = RegExp('[,;.!?()¿¡"«»]');

List<WrittenCitation> citationsIn(String text, List<BibleBook> books) {
  final names = {
    for (final book in books) ...{
      for (final alias in spanishBookAliases[book.id] ?? const <String>[])
        alias: book,
      searchWords(book.name).join(): book,
    },
  };
  final found = <WrittenCitation>{};
  for (final match in _numbers.allMatches(text)) {
    final chapter = int.parse(match.group(1) ?? '');
    final first = int.parse(match.group(2) ?? '');
    final last = int.parse(match.group(3) ?? '$first');
    final before = text.substring(0, match.start).split(_ending).last;
    final book = _bookIn(searchWords(before), names);
    if (book == null || chapter < 1 || first < 1 || last < first) continue;
    if (chapter > book.chapterCount) continue;
    found.add((
      book: book,
      chapter: chapter,
      firstVerse: first,
      lastVerse: last,
    ));
  }
  return found.toList();
}

BibleBook? _bookIn(List<String> words, Map<String, BibleBook> names) {
  for (var count = _maxBookWords; count > 0; count--) {
    if (count > words.length) continue;
    final book = names[words.sublist(words.length - count).join()];
    if (book != null) return book;
  }
  return null;
}
