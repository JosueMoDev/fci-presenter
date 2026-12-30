import 'package:core/src/bible/domain/bible_book.dart';
import 'package:core/src/bible/domain/spanish_books.dart';
import 'package:core/src/shared/search_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_reference.freezed.dart';

final _pattern = RegExp(r'^([123]?)([a-z]+)(\d+)?(?: (\d+))?$');
final _letterGap = RegExp('(?<=[a-z]) (?=[a-z])');
final _numberGap = RegExp(r'^([123]) (?=[a-z])|(?<=[a-z]) (?=\d)');

@freezed
abstract class BibleReference with _$BibleReference {
  const factory({required BibleBook book, required int chapter, int? verse}) =
      _BibleReference;

  static BibleReference? parse(String text, List<BibleBook> books) {
    final compact = searchWords(text)
        .join(' ')
        .replaceAll(_letterGap, '')
        .replaceAllMapped(_numberGap, (match) => match.group(1) ?? '');
    final match = _pattern.firstMatch(compact);
    if (match == null) return null;

    final book = _findBook('${match.group(1)}${match.group(2)}', books);
    if (book == null) return null;

    final first = int.tryParse(match.group(3) ?? '');
    final second = int.tryParse(match.group(4) ?? '');
    final isVerseOfOnlyChapter =
        book.chapterCount == 1 && first != null && second == null && first > 1;
    final reference = isVerseOfOnlyChapter
        ? BibleReference(book: book, chapter: 1, verse: first)
        : BibleReference(book: book, chapter: first ?? 1, verse: second);
    final isPossible =
        reference.chapter >= 1 && reference.chapter <= book.chapterCount;
    return isPossible ? reference : null;
  }

  static BibleBook? _findBook(String text, List<BibleBook> books) {
    final names = {
      for (final book in books) book: searchWords(book.name).join(),
    };
    bool matches(BibleBook book, bool Function(String name) test) =>
        test(names[book] ?? '');

    return books.where((book) => matches(book, (n) => n == text)).firstOrNull ??
        books
            .where(
              (book) => spanishBookAliases[book.id]?.contains(text) ?? false,
            )
            .firstOrNull ??
        books
            .where((book) => matches(book, (n) => n.startsWith(text)))
            .firstOrNull;
  }
}
