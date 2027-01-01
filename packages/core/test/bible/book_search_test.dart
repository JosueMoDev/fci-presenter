import 'package:core/core.dart';
import 'package:test/test.dart';

BibleBook _book(String id, String name, int chapters) => BibleBook(
  id: id,
  name: name,
  testament: Testament.newer,
  chapterCount: chapters,
);

void main() {
  final books = [
    _book('EXO', 'Éxodo', 40),
    _book('JHN', 'Juan', 21),
    _book('1CO', '1 Corintios', 16),
    _book('2CO', '2 Corintios', 13),
    _book('COL', 'Colosenses', 4),
    _book('1JN', '1 Juan', 5),
    _book('JUD', 'Judas', 1),
  ];

  List<String> found(String text) => [
    for (final book in BookSearch.of(text, books).books) book.id,
  ];

  (int, int?)? reference(String text) {
    final search = BookSearch.of(text, books);
    final result = search.referenceTo(search.books.first);
    return result == null ? null : (result.chapter, result.verse);
  }

  test('CA-02 accents and capitals do not matter', () {
    for (final text in ['exo', 'Éxodo', ' EXODO ']) {
      expect(found(text), ['EXO']);
    }
  });

  test('CA-03 the closest name goes first', () {
    expect(found('juan'), ['JHN', '1JN']);
    expect(found('co'), ['COL', '1CO', '2CO']);
    expect(found('corintios'), ['1CO', '2CO']);
    expect(found('1 co').first, '1CO');
    expect(found('1jn').first, '1JN');
  });

  test('CA-04 the numbers choose the chapter and the verse', () {
    expect(reference('juan'), (1, null));
    expect(reference('juan 3'), (3, null));
    expect(reference('juan3'), (3, null));
    expect(reference('Juan 3:16'), (3, 16));
    expect(reference('1 juan 2'), (2, null));
    expect(reference('corintios 13'), (13, null));
    expect(reference('judas 5'), (1, 5));
    expect(reference('juan 99'), isNull);
  });

  test('CA-05 CA-06 finds nothing or everything', () {
    expect(found('xyz'), isEmpty);
    expect(found(''), hasLength(books.length));
    expect(found('  '), hasLength(books.length));
  });
}
