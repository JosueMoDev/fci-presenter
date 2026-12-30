import 'package:core/core.dart';
import 'package:test/test.dart';

const _singleChapter = {'OBA', 'PHM', '2JN', '3JN', 'JUD'};
final List<BibleBook> _books = [
  for (final MapEntry(key: id, value: name) in spanishBookNames.entries)
    BibleBook(
      id: id,
      name: name,
      testament: Testament.old,
      chapterCount: _singleChapter.contains(id) ? 1 : 150,
    ),
];

const _chapter = BibleChapter(
  version: BibleVersion(
    id: '1',
    abbreviation: 'ABC',
    title: 'Versión',
    copyright: '© Editorial',
  ),
  book: BibleBook(
    id: 'JHN',
    name: 'Juan',
    testament: Testament.newer,
    chapterCount: 21,
  ),
  number: 3,
  blocks: [
    ChapterBlock(heading: 'Título'),
    ChapterBlock(
      verses: [
        VerseText(verse: 1, label: '1', text: 'Uno'),
        VerseText(verse: 2, label: '2-3', text: 'Dos'),
      ],
    ),
    ChapterBlock(
      verses: [VerseText(verse: 2, label: '2-3', text: 'continúa')],
    ),
  ],
);

void main() {
  test('there are 66 books and every one is found by its name', () {
    expect(_books, hasLength(66));
    for (final book in _books) {
      expect(BibleReference.parse('${book.name} 1', _books)?.book, book);
    }
  });

  for (final (text, book, chapter, verse) in [
    ('jn 3 16', 'JHN', 3, 16),
    ('Juan 3:16', 'JHN', 3, 16),
    ('san juan 3.16', 'JHN', 3, 16),
    ('jn3:16', 'JHN', 3, 16),
    ('1 co 13', '1CO', 13, null),
    ('1co13:4', '1CO', 13, 4),
    ('1 Juan 4:8', '1JN', 4, 8),
    ('ÉXODO 20', 'EXO', 20, null),
    ('sal 119 105', 'PSA', 119, 105),
    ('salmo 23', 'PSA', 23, null),
    ('fil 4 13', 'PHP', 4, 13),
    ('judas 24', 'JUD', 1, 24),
    ('apoc 21', 'REV', 21, null),
    ('mateo', 'MAT', 1, null),
  ]) {
    test('understands "$text"', () {
      final reference = BibleReference.parse(text, _books);

      expect(reference?.book.id, book);
      expect(reference?.chapter, chapter);
      expect(reference?.verse, verse);
    });
  }

  for (final text in ['', 'xyz 3', '3 16', 'juan 151', 'juan 0', 'jn 3 16 2']) {
    test('rejects "$text"', () {
      expect(BibleReference.parse(text, _books), isNull);
    });
  }

  test('CA-13 projects one verse at a time with only its short citation', () {
    final content = _chapter.toProjectable();

    expect(content.title, 'Juan 3 · ABC');
    expect(content.fragments, const [
      Fragment(id: 'verse-1', text: 'Uno', citation: 'Juan 3:1 · ABC'),
      Fragment(
        id: 'verse-2',
        text: 'Dos continúa',
        citation: 'Juan 3:2-3 · ABC',
      ),
    ]);
  });

  test('the service keeps the reference, never the text', () {
    final reference = _chapter.serviceReference(3);

    expect(reference?.title, 'Juan 3:2-3 · ABC');
    expect(reference?.origin.id, '1/JHN.3.2-3');
    expect(reference?.fragments, isEmpty);
    expect(_chapter.serviceReference(9), isNull);
  });

  test('CA-08 finds the group that holds a verse', () {
    expect(_chapter.verseWith(3)?.label, '2-3');
    expect(_chapter.verseWith(4), isNull);
  });

  test('CA-05 the same chapter is recognized in any version', () {
    bool isSame(String module, String id) =>
        _chapter.isSameReadingAs(ContentOrigin(module: module, id: id));

    expect(isSame('bible', '1/JHN.3'), isTrue);
    expect(isSame('bible', '2/JHN.3'), isTrue);
    expect(isSame('bible', '1/JHN.31'), isFalse);
    expect(isSame('bible', '1/1JN.3'), isFalse);
    expect(isSame('songs', '1/JHN.3'), isFalse);
  });

  test('CA-12 a verse id keeps its range, and the old ones still work', () {
    for (final (text, last) in [('7/JHN.3.16', 16), ('7/JHN.3.16-18', 18)]) {
      final id = VerseId.tryParse(text);
      expect(id?.verse, 16);
      expect(id?.lastVerse, last);
      expect('$id', text);
    }
  });
}
