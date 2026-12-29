import 'package:core/core.dart';
import 'package:test/test.dart';

ProjectableContent _content(String module, String id) => ProjectableContent(
  origin: ContentOrigin(module: module, id: id),
  title: id,
  fragments: const [Fragment(id: 'line-1', text: 'Texto')],
);

final ServicePlan _plan = [
  _content('announcements', 'a1'),
  _content('songs', 's1'),
  _content('bible', 'v1'),
  _content('songs', 's2'),
  _content('announcements', 'a2'),
  _content('songs', 's3'),
].fold(const ServicePlan(), (plan, content) => plan.add(content));

List<String> _ids(ServicePlan plan, ServiceSection section) => [
  for (final item in plan.itemsIn(section)) item.content.title,
];

void main() {
  test('every content goes to its own section', () {
    expect(_ids(_plan, ServiceSection.welcome), isEmpty);
    expect(_ids(_plan, ServiceSection.music), ['s1', 's2', 's3']);
    expect(_ids(_plan, ServiceSection.verses), ['v1']);
    expect(_ids(_plan, ServiceSection.announcements), ['a1', 'a2']);
  });

  test('moving and removing only affect their section', () {
    final moved = _plan.move(ServiceSection.music, 2, 0);
    expect(_ids(moved, ServiceSection.music), ['s3', 's1', 's2']);
    expect(_ids(moved, ServiceSection.announcements), ['a1', 'a2']);

    final removed = moved.removeAt(ServiceSection.music, 1);
    expect(_ids(removed, ServiceSection.music), ['s3', 's2']);
    expect(removed.items, hasLength(5));
  });

  test('there is only one welcome; the previous one is not lost', () {
    final first = _plan.useAsWelcome(1);
    expect(_ids(first, ServiceSection.welcome), ['a2']);
    expect(_ids(first, ServiceSection.announcements), ['a1']);

    final second = first.useAsWelcome(0);
    expect(_ids(second, ServiceSection.welcome), ['a1']);
    expect(_ids(second, ServiceSection.announcements), ['a2']);
  });

  test('an edited content keeps its place, a deleted one leaves', () {
    final edited = _content('songs', 's2').copyWith(title: 'Nuevo');

    expect(_ids(_plan.refresh(edited), ServiceSection.music), [
      's1',
      'Nuevo',
      's3',
    ]);
    expect(_ids(_plan.forget(edited.origin), ServiceSection.music), [
      's1',
      's3',
    ]);
  });
}
