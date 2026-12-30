import 'package:core/src/bible/domain/bible_book.dart';
import 'package:core/src/bible/domain/bible_reference.dart';
import 'package:core/src/bible/domain/spanish_books.dart';
import 'package:core/src/shared/search_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'book_search.freezed.dart';

final _numberAfterLetter = RegExp(r'(?<=\p{L})(?=\d)', unicode: true);
final _number = RegExp(r'^\d+$');

@freezed
abstract class BookSearch with _$BookSearch {
  const factory({
    required List<BibleBook> books,
    @Default([]) List<String> numbers,
  }) = _BookSearch;

  const new _();

  factory of(String text, List<BibleBook> books) {
    final words = searchWords(text.replaceAll(_numberAfterLetter, ' '));
    final numbers = <String>[];
    while (words.length > 1 && _number.hasMatch(words.last)) {
      numbers.insert(0, words.removeLast());
    }
    if (words.isEmpty) return BookSearch(books: books);
    final ranks = {for (final book in books) book: _rankOf(book, words)};
    return BookSearch(
      books: [
        for (var rank = 0; rank < _worstRank; rank++)
          ...books.where((book) => ranks[book] == rank),
      ],
      numbers: numbers,
    );
  }

  static const _worstRank = 4;

  static int _rankOf(BibleBook book, List<String> words) {
    final text = words.join();
    final name = searchWords(book.name).join();
    if (name == text) return 0;
    if (spanishBookAliases[book.id]?.contains(text) ?? false) return 1;
    if (name.startsWith(text)) return 2;
    return matchesWords(book.name, words) ? 3 : _worstRank;
  }

  BibleReference? referenceTo(BibleBook book) =>
      BibleReference.parse([book.name, ...numbers].join(' '), [book]);
}
