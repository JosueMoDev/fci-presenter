import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

Song _song(String id) => Song(id: id, title: id, lyrics: 'Letra de $id');

Announcement _announcement(String id) =>
    Announcement(id: id, title: id, text: 'Texto de $id');

final ServicePlan _plan = [
  _announcement('Bienvenidos').toProjectable(),
  _song('Uno').toProjectable(),
  _announcement('Retiro').toProjectable(),
  _song('Dos').toProjectable(),
  _song('Tres').toProjectable(),
].fold(const ServicePlan(), (plan, content) => plan.add(content));

Finder _item(ServiceSection section, int index) =>
    find.byKey(ValueKey('plan-${section.name}-$index'));

List<String> _saved(FakeServicePlanRepository service, ServiceSection section) {
  final plan = ServicePlan(items: service.saved);
  return [for (final item in plan.itemsIn(section)) item.content.title];
}

Future<void> _drag(WidgetTester tester, Finder item, double distance) async {
  final gesture = await tester.startGesture(
    tester.getCenter(item),
    kind: PointerDeviceKind.mouse,
  );
  const steps = 10;
  for (var step = 0; step < steps; step++) {
    await gesture.moveBy(Offset(0, distance / steps));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  late FakeServicePlanRepository service;

  setUp(() => service = FakeServicePlanRepository(_plan));

  testWidgets('the four sections are always there, in order', (tester) async {
    await pumpLibraryApp(tester);
    await openSection(tester, 'service');

    final heights = [
      for (final label in ['BIENVENIDA', 'MÚSICA', 'VERSÍCULOS', 'ANUNCIOS'])
        tester.getTopLeft(find.text(label)).dy,
    ];
    expect(heights, [...heights]..sort());
  });

  testWidgets('dragging a row changes the order inside its section', (
    tester,
  ) async {
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');

    await _drag(tester, _item(ServiceSection.music, 2), -160);

    expect(_saved(service, ServiceSection.music), ['Tres', 'Uno', 'Dos']);
    expect(_saved(service, ServiceSection.announcements), [
      'Bienvenidos',
      'Retiro',
    ]);
    expect(liveText(tester), isNull);
  });

  testWidgets('a row never leaves its section', (tester) async {
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');

    await _drag(tester, _item(ServiceSection.music, 0), 600);

    expect(_saved(service, ServiceSection.music), ['Dos', 'Tres', 'Uno']);
    expect(_saved(service, ServiceSection.announcements), hasLength(2));
  });

  testWidgets('a click opens the content and projects nothing', (tester) async {
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');

    await tapOn(tester, _item(ServiceSection.music, 1));

    expect(find.text('Letra de Dos'), findsOneWidget);
    expect(liveText(tester), isNull);
  });

  testWidgets('an announcement can be the welcome and be replaced', (
    tester,
  ) async {
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');
    expect(find.textContaining('márcalo como bienvenida'), findsOneWidget);

    await tapOn(tester, find.byTooltip('Usar como bienvenida').first);
    expect(_saved(service, ServiceSection.welcome), ['Bienvenidos']);
    expect(_item(ServiceSection.welcome, 0), findsOneWidget);

    await tapOn(tester, find.byTooltip('Usar como bienvenida'));
    expect(_saved(service, ServiceSection.welcome), ['Retiro']);
    expect(_saved(service, ServiceSection.announcements), ['Bienvenidos']);
  });

  testWidgets('removes only the chosen row', (tester) async {
    await pumpLibraryApp(tester, service: service);
    await openSection(tester, 'service');

    await tapOn(
      tester,
      find.descendant(
        of: _item(ServiceSection.music, 1),
        matching: find.byTooltip('Quitar del servicio'),
      ),
    );

    expect(_saved(service, ServiceSection.music), ['Uno', 'Tres']);
  });
}
