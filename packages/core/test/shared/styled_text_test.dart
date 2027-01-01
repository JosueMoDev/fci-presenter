import 'package:core/core.dart';
import 'package:test/test.dart';

const Set<TextFormat> _highlight = {TextFormat.highlight};

void main() {
  const plain = StyledText('Nada nos separa');
  final marked = plain.toggled(TextFormat.highlight, 9, 15);

  test('053 RF-4 a format goes on and off', () {
    expect(marked.runs.map((run) => run.text), ['Nada nos ', 'separa']);
    expect(marked.runs.last.formats, _highlight);
    expect(marked.toggled(TextFormat.highlight, 9, 15), plain);
    final half = marked.toggled(TextFormat.highlight, 0, 12);
    expect(half.runs.single.formats, _highlight);
    final both = marked.toggled(TextFormat.bold, 5, 11);
    expect(both.runs.map((run) => run.text), ['Nada ', 'nos ', 'se', 'para']);
    expect(both.runs[2].formats, {TextFormat.bold, TextFormat.highlight});
  });

  test('053 RF-4 the cursor knows its format', () {
    expect(marked.formatsIn(9, 9), isEmpty);
    expect(marked.formatsIn(10, 10), _highlight);
    expect(marked.formatsIn(0, 15), isEmpty);
    expect(marked.formatsIn(9, 15), _highlight);
    expect(const StyledText('').formatsIn(0, 0), isEmpty);
  });

  test('053 RF-4 what is written keeps the format around it', () {
    String highlighted(StyledText text) => [
      for (final run in text.runs)
        if (run.formats.contains(TextFormat.highlight)) run.text,
    ].join('|');

    expect(
      highlighted(marked.edited('Nada nos separará', caret: 17)),
      'separará',
    );
    expect(highlighted(marked.edited('Hoy nada nos separa')), 'separa');
    expect(highlighted(marked.edited('Nada nos para', caret: 9)), 'para');
    expect(highlighted(marked.edited('', caret: 0)), isEmpty);
    expect(
      plain
          .edited('Nada nos separaX', caret: 16, typing: _highlight)
          .runs
          .last
          .text,
      'X',
    );
    final repeated = const StyledText('aa').toggled(TextFormat.bold, 1, 2);
    expect(repeated.edited('aaa', caret: 1).runs.first.text, 'aa');
  });

  test('053 RF-4 it is cut, joined, trimmed and stored', () {
    expect(marked.part(0, 11).joinedWith(marked.part(11)), marked);
    const spaced = StyledText(
      '  Ya ',
      marks: [TextMark(format: TextFormat.bold, start: 0, end: 5)],
    );
    expect(
      spaced.trimmed,
      const StyledText(
        'Ya',
        marks: [TextMark(format: TextFormat.bold, start: 0, end: 2)],
      ),
    );
    expect(const StyledText('  ').trimmed, const StyledText(''));
    expect(StyledText.fromJson(marked.toJson()), marked);
    expect(StyledText.fromJson('x'), const StyledText(''));
    expect(
      StyledText.fromJson(const {
        'text': 'Ya',
        'marks': [
          {'format': 'bold', 'start': 0, 'end': 9},
          {'format': 'other', 'start': 0, 'end': 1},
          7,
        ],
      }),
      const StyledText('Ya'),
    );
  });
}
