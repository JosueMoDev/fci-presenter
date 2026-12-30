import 'package:core/core.dart';
import 'package:test/test.dart';

ProjectableContent _verse(
  String label, {
  String version = 'RVR1960',
  String book = 'GEN',
  int chapter = 1,
}) => ProjectableContent(
  origin: ContentOrigin(module: 'bible', id: '$version/$book.$chapter.$label'),
  title: '$book $chapter:$label · $version',
  fragments: const [],
);

List<String> _added(List<ProjectableContent> verses) => [
  for (final item
      in verses
          .fold(const ServicePlan(), (plan, verse) => plan.add(verse))
          .items)
    item.content.title,
];

void main() {
  for (final order in [
    ['1', '2', '3', '4', '5'],
    ['5', '4', '3', '2', '1'],
    ['1', '3', '5', '2', '4'],
    ['1-2', '4-5', '3'],
    ['2', '1-5', '3', '5'],
  ]) {
    test('CA-11 $order become a single item', () {
      expect(_added(order.map(_verse).toList()), ['GEN 1:1-5 · RVR1960']);
    });
  }

  test('CA-11 the item knows all its verses', () {
    final plan = const ServicePlan().add(_verse('1')).add(_verse('2'));

    expect(plan.items.single.content.origin.id, 'RVR1960/GEN.1.1-2');
    expect(plan.holderOf(_verse('2')), plan.items.single.content);
    expect(plan.holderOf(_verse('3')), isNull);
  });

  test('CA-11 separate verses, chapters, books and versions stay apart', () {
    expect(
      _added([
        _verse('1'),
        _verse('3'),
        _verse('2', chapter: 2),
        _verse('2', book: 'EXO'),
        _verse('2', version: 'NTV'),
      ]),
      hasLength(5),
    );
  });

  test('CA-11 joining keeps the place of the first item', () {
    expect(_added([_verse('1'), _verse('9'), _verse('3'), _verse('2')]), [
      'GEN 1:1-3 · RVR1960',
      'GEN 1:9 · RVR1960',
    ]);
  });
}
