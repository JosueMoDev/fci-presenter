import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  const sermon = Sermon(
    topic: ' La fe ',
    points: [
      SermonPoint(
        id: 'a',
        text: 'Creer',
        marks: [TextMark(format: TextFormat.bold, start: 0, end: 5)],
        subpoints: [StyledText('Hebreos 11')],
      ),
      SermonPoint(id: 'b', text: 'Esperar'),
      SermonPoint(id: 'c', text: 'Actuar'),
    ],
  );

  List<Fragment> fragmentsIn(PointsMode mode) =>
      sermon.copyWith(pointsMode: mode).pointsContent().fragments;

  List<List<int>> numbersIn(PointsMode mode) => [
    for (final fragment in fragmentsIn(mode))
      [
        for (final point in fragment.points?.points ?? const <SlidePoint>[])
          point.number,
      ],
  ];

  test('053 RF-6 each way shows its points with their own number', () {
    expect(numbersIn(PointsMode.oneByOne), [
      [1],
      [2],
      [3],
    ]);
    expect(numbersIn(PointsMode.adding), [
      [1],
      [1, 2],
      [1, 2, 3],
    ]);
    expect(numbersIn(PointsMode.together), [
      [1, 2, 3],
    ]);
  });

  test('053 RF-6 only the ones already shown are dimmed', () {
    final last = fragmentsIn(PointsMode.adding).last.points;
    expect(last?.points.map((it) => it.isPast), [true, true, false]);
    expect(last?.topic, 'La fe');
    final all = fragmentsIn(PointsMode.together).single;
    expect(all.points?.points.any((it) => it.isPast), isFalse);
    expect(all.text, 'Creer\nEsperar\nActuar');
  });

  test('053 RF-6 the live point is found in each way', () {
    expect(sermon.fragmentIdOf('b'), 'b');
    final together = sermon.copyWith(pointsMode: PointsMode.together);
    expect(
      together.pointsContent().fragments.single.id,
      together.fragmentIdOf('b'),
    );
    expect(
      const Sermon(pointsMode: PointsMode.together).pointsContent().fragments,
      isEmpty,
    );
  });

  test('046 CA-03 the number follows the order', () {
    final fragments = fragmentsIn(PointsMode.adding);
    expect(fragments.map((it) => it.citation), [
      'Punto 1',
      'Punto 2',
      'Punto 3',
    ]);
    expect(fragments.map((it) => it.text), ['Creer', 'Esperar', 'Actuar']);
    expect(fragments.every((it) => it.layout == FragmentLayout.point), isTrue);
  });

  test('046 CA-10 a live point travels to the outputs', () {
    for (final mode in PointsMode.values) {
      final content = sermon.copyWith(pointsMode: mode).pointsContent();
      final state = ProjectionState(
        liveContent: content,
        liveFragment: content.fragments.first,
      );
      expect(ProjectionState.fromJson(state.toJson()), state);
    }
  });

  test('053 RF-9 the design of the card travels to the outputs', () {
    for (final design in CardDesign.values) {
      final card = Sermon(topic: 'La fe', design: design).toProjectable();
      final state = ProjectionState(
        liveContent: card,
        liveFragment: card.fragments.single,
      );
      expect(ProjectionState.fromJson(state.toJson()), state);
      expect(card.fragments.single.design, design);
    }
  });

  test('053 RF-3 the explanation of before is a subpoint', () {
    final points = SermonPoint.listFromJson(const [
      {'id': 'a', 'text': 'Creer', 'detail': 'Hebreos 11'},
      {'id': 'b', 'text': 'Esperar', 'detail': ' '},
    ]);
    expect(points.first.subpoints, const [StyledText('Hebreos 11')]);
    expect(points.last.subpoints, isEmpty);
    expect(
      SermonPoint.listFromJson([
        for (final point in sermon.points) point.toJson(),
      ]),
      sermon.points,
    );
  });

  test('046 CA-09 the points do not complete nor enable the card', () {
    final points = sermon.copyWith(topic: '');
    expect(points.hasCard, isFalse);
    expect(points.isEmpty, isFalse);
    expect(points.isComplete, isFalse);
    expect(const Sermon(topic: 'La fe').hasCard, isTrue);
    expect(const Sermon().isEmpty, isTrue);
    expect(const Sermon(design: CardDesign.top).isEmpty, isTrue);
  });

  test('053 RF-2 the title goes before the name, never alone', () {
    final ana = const Sermon().withPreacher('Ana López');
    expect(ana.fullPreacher, 'Hermano Ana López');
    expect(
      ana.copyWith(title: PreacherTitle.womanPastor).fullPreacher,
      'Pastora Ana López',
    );
    expect(ana.withPreacher(' ').fullPreacher, isEmpty);
    const old = Sermon(preacher: 'Ana Ruiz');
    expect(old.shownTitle, isNull);
    expect(old.withPreacher('Ana R').fullPreacher, 'Ana R');
  });

  test('053 RF-2 a title written by hand is recognized', () {
    for (final (written, title, name) in [
      ('Hna. Yami', PreacherTitle.sister, 'Yami'),
      ('hermana Yami', PreacherTitle.sister, 'Yami'),
      ('Hrn Luis', PreacherTitle.brother, 'Luis'),
      ('Hno.Luis', PreacherTitle.brother, 'Luis'),
      ('Pastor Juan Pérez', PreacherTitle.pastor, 'Juan Pérez'),
      ('PASTORA Ana', PreacherTitle.womanPastor, 'Ana'),
      ('Pastor', null, 'Pastor'),
      ('Pastoriza Gil', null, 'Pastoriza Gil'),
      ('Ana Ruiz', null, 'Ana Ruiz'),
    ]) {
      expect(PreacherTitle.separate(written), (
        title: title,
        name: name,
      ), reason: written);
    }
  });

  test('053 RF-4 what is live after saving', () {
    final live = sermon.pointsContent();
    String? after(Sermon changed, Fragment shown, [ProjectableContent? from]) =>
        changed.pointsAfter(from ?? live, shown)?.fragmentId;

    expect(after(sermon, live.fragments[1]), 'b');
    final together = sermon.copyWith(pointsMode: PointsMode.together);
    expect(after(together, live.fragments[1]), together.fragmentIdOf('b'));
    final all = together.pointsContent();
    expect(after(sermon, all.fragments.single, all), 'a');
    expect(after(sermon.copyWith(points: []), live.fragments[1]), isNull);

    final shorter = sermon.copyWith(points: [...sermon.points]..removeAt(1));
    final kept = shorter.pointsAfter(live, live.fragments[1]);
    expect(kept?.fragmentId, 'b');
    expect(kept?.content.fragments.map((it) => it.id), ['a', 'b', 'c']);
  });
}
