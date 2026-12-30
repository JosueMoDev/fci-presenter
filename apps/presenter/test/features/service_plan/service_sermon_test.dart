import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/service_app.dart';

void main() {
  Future<ServiceApp> openSermon(
    WidgetTester tester, {
    ServicePlan plan = const ServicePlan(),
  }) async {
    final app = ServiceApp(plan: plan);
    await app.open(tester);
    await openStep(tester, ServiceStep.sermon);
    return app;
  }

  Future<void> addVerses(WidgetTester tester, List<int> verses) async {
    await tapAndSettle(tester, keyed('verse-search'));
    await tapAndSettle(tester, keyed('book-JHN'));
    await tapAndSettle(tester, keyed('chapter-3'));
    for (final verse in verses) {
      await tapAndSettle(tester, keyed('passage-verse-$verse'));
    }
    expect(
      inside(keyed('passage-confirm'), find.text('Agregar')),
      findsOneWidget,
    );
    await tapAndSettle(tester, keyed('passage-confirm'));
  }

  List<String> added(ServiceApp app) => [
    for (final item in app.service.plan.itemsIn(ServiceSection.verses))
      item.content.title,
  ];

  testWidgets('CA-14 the sample changes while writing and the card is live', (
    tester,
  ) async {
    final app = await openSermon(tester);
    final project = keyed('project-sermon');
    expect(tester.widget<ButtonStyleButton>(project).enabled, isFalse);

    await write(tester, 'sermon-topic', 'La fe');
    await write(tester, 'sermon-preacher', 'Ana Ruiz');

    for (final text in ['La fe', 'Ana Ruiz']) {
      expect(
        inside(keyed('sermon-sample'), find.text(text, findRichText: true)),
        findsOneWidget,
      );
    }
    expect(app.liveText, welcomeText);
    expect(
      app.service.plan.sermon,
      const Sermon(topic: 'La fe', preacher: 'Ana Ruiz'),
    );

    await tapAndSettle(tester, project);
    expect(app.liveText, 'La fe');
    expect(find.text('Preparado: Tarjeta de la predicación'), findsOneWidget);

    await write(tester, 'sermon-topic', 'Otra');
    expect(app.liveText, 'La fe');
  });

  testWidgets('CA-10 verses and ranges are added without repeating', (
    tester,
  ) async {
    final app = await openSermon(tester);

    await addVerses(tester, [4]);
    await addVerses(tester, [4]);
    expect(added(app), ['Juan 3:4 · ABC']);
    expect(planRow(ServiceSection.verses, 0), findsOneWidget);
    expect(app.liveText, welcomeText);

    await addVerses(tester, [1, 2]);
    expect(added(app), ['Juan 3:1-4 · ABC']);
  });

  testWidgets('CA-21 CA-22 a verse is projected and removed', (tester) async {
    final app = await openSermon(
      tester,
      plan: const ServicePlan().add(passageOfJohn('1-3')),
    );
    final row = planRow(ServiceSection.verses, 0);

    await projectRow(tester, row);
    expect(app.liveText, 'Juan 3, texto 1.');
    expect(inside(row, find.text('En vivo')), findsOneWidget);

    await removeRow(tester, row);
    expect(app.live, const ProjectionState());
    expect(added(app), isEmpty);
  });
}
