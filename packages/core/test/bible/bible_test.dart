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

  test('projects one verse at a time with citation and attribution', () {
    final content = _chapter.toProjectable();

    expect(content.title, 'Juan 3 · ABC');
    expect(content.fragments, const [
      Fragment(
        id: 'verse-1',
        text: 'Uno',
        citation: 'Juan 3:1 · ABC',
        attribution: '© Editorial',
      ),
      Fragment(
        id: 'verse-2',
        text: 'Dos continúa',
        citation: 'Juan 3:2-3 · ABC',
        attribution: '© Editorial',
      ),
    ]);
  });

  test('the service keeps the reference, never the text', () {
    final reference = _chapter.serviceReference(2);

    expect(reference?.title, 'Juan 3:2-3 · ABC');
    expect(reference?.fragments, isEmpty);
    expect(VerseId.tryParse(reference?.origin.id ?? ''), _chapter.verseId(2));
    expect(_chapter.serviceReference(9), isNull);
  });
}
