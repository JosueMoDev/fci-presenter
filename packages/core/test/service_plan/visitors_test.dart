import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  Visitors visitors(int count) => Visitors(
    names: [for (var number = 1; number <= count; number++) 'Visita $number'],
  );

  test('047 CA-01 names come by line or comma, without repeating', () {
    final added = const Visitors(names: ['Ana Ruiz'])
        .withNamesFrom('1. Luis,  ana   ruiz \r\nFamilia Pérez;Luis\n\n• José')
        .withNamesFrom('jose');
    expect(added.names, ['Ana Ruiz', 'Luis', 'Familia Pérez', 'José', 'jose']);
  });

  test('047 CA-02 a name changes or leaves, never blank nor repeated', () {
    const some = Visitors(names: ['Ana', 'Luis']);
    expect(some.withName(0, ' Ana  Ruiz ').names, ['Ana Ruiz', 'Luis']);
    expect(some.withName(0, 'ANA').names, ['ANA', 'Luis']);
    expect(some.withName(0, ' '), some);
    expect(some.withName(0, 'luis'), some);
    expect(some.withoutName(0).names, ['Luis']);
  });

  test('047 CA-04 CA-07 CA-10 few come one by one, many by three', () {
    expect(const Visitors().toProjectable().fragments, isEmpty);
    for (final (count, pages) in [
      (1, [1, 0]),
      (2, [1, 1, 0]),
      (9, [1, 1, 1, 1, 1, 1, 1, 1, 1, 0]),
      (10, [2, 3, 2, 3, 0]),
      (12, [3, 3, 3, 3, 0]),
      (13, [2, 3, 2, 3, 3, 0]),
    ]) {
      final fragments = visitors(count).toProjectable().fragments;
      expect(visitors(count).pageCount, pages.length);
      expect(fragments.map((it) => it.id).toSet(), hasLength(pages.length));
      expect(fragments.map((it) => it.names.length), pages);
      expect([
        for (final fragment in fragments) ...fragment.names,
      ], visitors(count).names);
      expect(fragments.map((it) => it.text).toSet(), {'¡Bienvenidos!'});
    }
  });

  test('047 CA-12 only the automatic pace carries a time', () {
    expect(visitors(2).toProjectable().passesAlone, isTrue);
    final manual = visitors(2).copyWith(passesAlone: false);
    expect(manual.toProjectable().passesAlone, isFalse);
    expect(manual.withNamesFrom('Eva').passesAlone, isFalse);
  });

  test('047 CA-09 the greeting travels to the outputs', () {
    final content = visitors(19).toProjectable();
    final state = ProjectionState(
      liveContent: content,
      liveFragment: content.fragments.last,
    );
    expect(ProjectionState.fromJson(state.toJson()), state);
  });

  test('047 only names make a service worth finishing', () {
    expect(const ServicePlan().isEmpty, isTrue);
    expect(ServicePlan(visitors: visitors(1)).isEmpty, isFalse);
    expect(
      const ServicePlan(visitors: Visitors(message: 'Hola')).isEmpty,
      isTrue,
    );
  });
}
