import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  const sermon = Sermon(
    points: [
      SermonPoint(id: 'a', text: 'Creer', detail: 'Hebreos 11'),
      SermonPoint(id: 'b', text: 'Esperar'),
      SermonPoint(id: 'c', text: 'Actuar'),
    ],
  );

  List<String> textsFrom(String written) => [
    for (final point in const Sermon().withPointsFrom(written).points)
      point.text,
  ];

  test('046 CA-02 each line is a point, without its number or bullet', () {
    expect(
      textsFrom(
        '1. Creer\r\n2) Esperar\n\n  3.Actuar\n4 - Amar\n'
        'Punto 5: Servir\n•\tOrar\n- Dar\n* Ir\n– Volver\nPunto 9\n6.\n',
      ),
      [
        'Creer',
        'Esperar',
        'Actuar',
        'Amar',
        'Servir',
        'Orar',
        'Dar',
        'Ir',
        'Volver',
        'Punto 9',
      ],
    );
  });

  test('046 CA-02 a number that belongs to the text stays', () {
    const texts = [
      '3:16 es la clave',
      '1 Corintios 13',
      '2.5 kilos',
      '10 mandamientos',
      '2026: un año nuevo',
    ];
    expect(textsFrom(texts.join('\n')), texts);
  });

  test('046 CA-01 the added ones go last with their own id', () {
    final added = sermon.withPointsFrom('Amar\nAmar').points;
    expect(added, hasLength(5));
    expect(added.take(3), sermon.points);
    expect({for (final point in added) point.id}, hasLength(5));
  });

  test('046 CA-01 a point changes, moves and leaves', () {
    final changed = sermon.withPoint(
      const SermonPoint(id: 'b', text: 'Confiar'),
    );
    expect(changed.points[1].text, 'Confiar');
    expect(sermon.withPoint(const SermonPoint(id: 'b', text: ' ')), sermon);
    expect(sermon.withoutPoint('a').points.map((it) => it.id), ['b', 'c']);
    expect(sermon.withPointMoved(0, 2).points.map((it) => it.id), [
      'b',
      'c',
      'a',
    ]);
  });

  test('046 CA-03 CA-11 the number follows the order', () {
    final fragments = sermon.withPointMoved(0, 2).pointsContent().fragments;
    expect(fragments.map((it) => it.citation), [
      'Punto 1',
      'Punto 2',
      'Punto 3',
    ]);
    expect(fragments.map((it) => it.text), ['Esperar', 'Actuar', 'Creer']);
    expect(fragments.map((it) => it.attribution), [null, null, 'Hebreos 11']);
    expect(fragments.every((it) => it.layout == FragmentLayout.point), isTrue);
  });

  test('046 CA-10 a live point travels to the outputs', () {
    final content = sermon.pointsContent();
    final state = ProjectionState(
      liveContent: content,
      liveFragment: content.fragments.first,
    );
    expect(ProjectionState.fromJson(state.toJson()), state);
  });

  test('046 CA-09 the points do not complete nor enable the card', () {
    expect(sermon.hasCard, isFalse);
    expect(sermon.isEmpty, isFalse);
    expect(sermon.isComplete, isFalse);
    expect(const Sermon(topic: 'La fe').hasCard, isTrue);
    expect(const Sermon().isEmpty, isTrue);
  });
}
