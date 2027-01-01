import 'package:core/core.dart';
import 'package:test/test.dart';

const _chapter = BibleChapter(
  version: BibleVersion(id: '7', abbreviation: 'ABC', title: 'Prueba'),
  book: BibleBook(
    id: 'JHN',
    name: 'Juan',
    testament: Testament.newer,
    chapterCount: 21,
  ),
  number: 3,
  blocks: [
    ChapterBlock(
      verses: [
        VerseText(verse: 1, label: '1', text: 'Uno'),
        VerseText(verse: 2, label: '2-3', text: 'Dos y tres'),
        VerseText(verse: 4, label: '4', text: 'Cuatro'),
        VerseText(verse: 5, label: '5', text: 'Cinco'),
      ],
    ),
  ],
);

void main() {
  test('CA-10 the order of the ends does not matter', () {
    for (final (from, to) in [(1, 4), (4, 1)]) {
      final reference = _chapter.passageReference(from, to);

      expect(reference?.origin.id, '7/JHN.3.1-4');
      expect(reference?.title, 'Juan 3:1-4 · ABC');
    }
  });

  test('CA-10 a single verse and grouped verses keep their number', () {
    expect(_chapter.passageReference(4, 4)?.title, 'Juan 3:4 · ABC');
    expect(_chapter.passageReference(2, 2)?.title, 'Juan 3:2-3 · ABC');
    expect(_chapter.passageReference(9, 9), isNull);
  });

  test('CA-21 a passage only holds its verses and stops at the end', () {
    final id = VerseId.tryParse('7/JHN.3.2-4');
    final content = id == null ? null : _chapter.passageContent(id);

    expect(content?.origin, _chapter.toProjectable().origin);
    expect(content?.fragments.map((part) => part.text), [
      'Dos y tres',
      'Cuatro',
    ]);

    var state = applyCommand(
      const ProjectionState(),
      Project(
        content: content ?? _chapter.toProjectable(),
        fragmentId: BibleChapter.fragmentId(2),
      ),
    );
    for (var time = 0; time < 3; time++) {
      state = applyCommand(state, const Next());
    }
    expect(state.liveFragment?.text, 'Cuatro');
  });
}
