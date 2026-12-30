import 'package:core/core.dart';
import 'package:test/test.dart';

const _song = Song(id: 'song', title: 'Canta', lyrics: 'Uno\n\nDos');
const _notice = Announcement(id: 'n', title: 'Retiro', text: 'Pronto');

ProjectableContent _passage(String verses) => ProjectableContent(
  origin: ContentOrigin(module: BibleChapter.module, id: '7/JHN.3.$verses'),
  title: 'Juan 3:$verses · ABC',
  fragments: const [],
);

List<ServiceStep> _readyIn(ServicePlan plan) => [
  for (final step in ServiceStep.values)
    if (plan.isReady(step)) step,
];

List<String> _titlesIn(ServicePlan plan, ServiceSection section) => [
  for (final item in plan.itemsIn(section)) item.content.title,
];

void main() {
  const empty = ServicePlan();

  test('CA-08 a new service only has the fixed steps ready', () {
    expect(_readyIn(empty), [ServiceStep.welcome, ServiceStep.announcements]);
  });

  test('CA-08 each step is ready with what it needs', () {
    expect(
      _readyIn(empty.withReading(_passage('16'))),
      contains(ServiceStep.reading),
    );
    expect(
      _readyIn(empty.add(_song.toProjectable())),
      contains(ServiceStep.music),
    );
    for (final (topic, preacher, isReady) in [
      ('La fe', 'Ana', true),
      ('La fe', ' ', false),
      ('', 'Ana', false),
    ]) {
      final plan = empty.copyWith(
        sermon: Sermon(topic: topic, preacher: preacher),
      );
      expect(plan.isReady(ServiceStep.sermon), isReady);
    }
    expect(empty.add(_passage('16')).isReady(ServiceStep.sermon), isFalse);
  });

  test('CA-09 there is one reading and another one replaces it', () {
    final plan = empty.withReading(_passage('1-5')).withReading(_passage('16'));

    expect(_titlesIn(plan, ServiceSection.reading), ['Juan 3:16 · ABC']);
  });

  test('CA-09 the reading never joins the verses of the sermon', () {
    final plan = empty.withReading(_passage('16')).add(_passage('17'));

    expect(_titlesIn(plan, ServiceSection.reading), ['Juan 3:16 · ABC']);
    expect(_titlesIn(plan, ServiceSection.verses), ['Juan 3:17 · ABC']);
    expect(plan.holderOf(_passage('17'))?.title, 'Juan 3:17 · ABC');
  });

  test('CA-20 the same song or announcement is not added twice', () {
    final plan = [
      _song,
      _song,
    ].fold(empty, (plan, song) => plan.add(song.toProjectable()));

    expect(plan.items, hasLength(1));
    final notices = plan
        .add(_notice.toProjectable())
        .add(_notice.toProjectable());
    expect(notices.itemsIn(ServiceSection.announcements), hasLength(1));
  });

  test('CA-04 the fixed texts alone are nothing to finish', () {
    expect(empty.isEmpty, isTrue);
    expect(empty.copyWith(welcome: 'Hola').isEmpty, isTrue);
    expect(empty.add(_song.toProjectable()).isEmpty, isFalse);
    expect(
      empty.copyWith(sermon: const Sermon(topic: 'La fe')).isEmpty,
      isFalse,
    );
  });

  test('CA-06 the welcome starts written and is a single fragment', () {
    expect(empty.welcome, 'Bienvenidos a Fraternidad Cristiana');

    final content = welcomeContent('Bienvenidos\n\nPasen adelante');

    expect(content.title, 'Bienvenida');
    expect(content.fragments.single.text, 'Bienvenidos\n\nPasen adelante');
  });

  test('CA-14 the sermon card goes at the bottom with both texts', () {
    const sermon = Sermon(topic: ' La fe ', preacher: 'Ana Ruiz');

    final card = sermon.toProjectable();

    expect(card.title, 'Tarjeta de la predicación');
    expect(card.fragments.single.text, 'La fe');
    expect(card.fragments.single.attribution, 'Ana Ruiz');
    expect(card.fragments.single.layout, FragmentLayout.lowerCard);
  });
}
