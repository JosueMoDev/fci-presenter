import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  OutlineLine line(String id, String text, {bool isSubpoint = false}) =>
      OutlineLine(id: id, text: StyledText(text), isSubpoint: isSubpoint);

  final outline = PointOutline([
    line('a', 'Uno'),
    line('a1', 'uno a', isSubpoint: true),
    line('a2', 'uno b', isSubpoint: true),
    line('b', 'Dos'),
    line('c', 'Tres'),
    line('c1', 'tres a', isSubpoint: true),
  ]);

  List<String> shape(PointOutline outline) => [
    for (final line in outline.lines)
      '${line.isSubpoint ? '- ' : ''}${line.text.text}',
  ];

  List<String> pasted(String written) => [
    for (final (:text, :isSubpoint) in pastedLinesIn(written))
      '${isSubpoint ? '- ' : ''}$text',
  ];

  test('053 RF-4 a pasted list loses its numbers and bullets', () {
    expect(
      pasted(
        '1. Creer\r\n2) Esperar\n\n  3.Actuar\n4 - Amar\nPunto 5: Servir\n6.\n',
      ),
      ['Creer', 'Esperar', 'Actuar', 'Amar', 'Servir'],
    );
    expect(pasted('- Dar\n• Ir\n* Volver\na) Orar\n– Leer'), [
      'Dar',
      'Ir',
      'Volver',
      'Orar',
      'Leer',
    ]);
  });

  test('053 RF-4 what hangs from a numbered point is a subpoint', () {
    expect(
      pasted('1. Uno\n- a\n•\tb\na) c\n   d\n\te\no\tf\nSuelto\n2. Dos\nb. g'),
      ['Uno', '- a', '- b', '- c', '- d', '- e', '- f', 'Suelto', 'Dos', '- g'],
    );
  });

  test('053 RF-4 a number that belongs to the text stays', () {
    const texts = [
      '3:16 es la clave',
      '1 Corintios 13',
      '2.5 kilos',
      '10 mandamientos',
      '2026: un año nuevo',
      'O todo o nada',
    ];
    expect(pasted(texts.join('\n')), texts);
  });

  test('053 RF-4 it comes from the points and goes back', () {
    final points = outline.points;
    expect(points.map((point) => point.text), ['Uno', 'Dos', 'Tres']);
    expect(points.first.subpoints.map((it) => it.text), ['uno a', 'uno b']);
    expect(PointOutline.of(points).points, points);
    expect(PointOutline.of(const []).lines, hasLength(1));
    expect(PointOutline.of(const []).points, isEmpty);
  });

  test('053 RF-4 empty lines are not saved', () {
    final gaps = PointOutline([
      line('a', ' '),
      line('b', 'suelto', isSubpoint: true),
      line('c', ''),
      line('d', 'abajo', isSubpoint: true),
      line('e', '', isSubpoint: true),
    ]);
    expect(gaps.points.single.text, 'suelto');
    expect(gaps.points.single.subpoints.single.text, 'abajo');
  });

  test('053 RF-4 a point moves with its subpoints', () {
    expect(shape(outline.moved('a', 1)), [
      'Dos',
      'Uno',
      '- uno a',
      '- uno b',
      'Tres',
      '- tres a',
    ]);
    expect(outline.moved('a', 1).moved('a', -1), outline);
    expect(shape(outline.moved('c', -1)).skip(3), ['Tres', '- tres a', 'Dos']);
    expect(outline.moved('a', -1), outline);
    expect(outline.moved('c', 1), outline);
  });

  test('053 RF-4 a subpoint moves inside its point', () {
    expect(shape(outline.moved('a1', 1)).take(3), [
      'Uno',
      '- uno b',
      '- uno a',
    ]);
    expect(outline.moved('a1', -1), outline);
    expect(outline.moved('a2', 1), outline);
    expect(outline.moved('c1', 1), outline);
  });

  test('053 RF-4 the first line is always a point', () {
    expect(outline.withLevel('a', isSubpoint: true), outline);
    final sub = outline.withLevel('b', isSubpoint: true);
    expect(sub.points, hasLength(2));
    expect(sub.withLevel('b', isSubpoint: false), outline);
    expect(
      [for (var i = 0; i < 6; i++) outline.numberOf(i)],
      [1, 1, 1, 2, 3, 3],
    );
  });

  test('053 RF-4 Enter makes the next one', () {
    final (cut, place) = outline.split('b', 1);
    expect(shape(cut).sublist(3, 5), ['D', 'os']);
    expect(place, (id: cut.lines[4].id, offset: 0));

    final (after, _) = outline.split('a', 3);
    expect(shape(after).sublist(2, 5), ['- uno b', '', 'Dos']);

    final (sub, added) = outline.split('a2', 5);
    expect(shape(sub)[3], '- ');
    final (point, _) = sub.split(added.id, 0);
    expect(shape(point)[3], '');
  });

  test('053 RF-4 a line joins the one before', () {
    final (joined, place) = outline.joinedWithPrevious('b');
    expect(shape(joined)[2], '- uno bDos');
    expect(place, (id: 'a2', offset: 5));
    expect(outline.joinedWithPrevious('a').$1, outline);
  });

  test('053 RF-4 several lines are pasted where the cursor is', () {
    final empty = PointOutline([line('x', '')]);
    final (list, place) = empty.pasted('x', 0, 0, '1. A\n- b\n2. C');
    expect(shape(list), ['A', '- b', 'C']);
    expect(place, (id: list.lines.last.id, offset: 1));

    final (inside, _) = outline.pasted('b', 2, 2, 'X\nY');
    expect(shape(inside).sublist(3, 7), ['Do', 'X', 'Ys', 'Tres']);
    expect(outline.pasted('b', 0, 0, '\n\n').$1, outline);
  });

  test('053 RF-5 each line knows which point it belongs to', () {
    expect(outline.pointAt('a2'), 0);
    expect(outline.pointAt('c1'), 2);
    expect(outline.pointAt('nothing'), isNull);
    expect(PointOutline([line('x', '')]).pointAt('x'), isNull);
  });
}
