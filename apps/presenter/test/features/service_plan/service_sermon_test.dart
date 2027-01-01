import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/focus.dart';
import '../../support/marks.dart';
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

    for (final text in ['La fe', 'Hermano Ana Ruiz']) {
      expect(
        inside(keyed('sermon-sample'), find.text(text, findRichText: true)),
        findsOneWidget,
      );
    }
    expect(app.liveText, welcomeText);
    expect(
      app.service.plan.sermon,
      const Sermon(
        topic: 'La fe',
        preacher: 'Ana Ruiz',
        title: PreacherTitle.brother,
      ),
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

  Finder sampled(String text) =>
      inside(keyed('sermon-sample'), find.text(text, findRichText: true));

  testWidgets('053 RF-1 RF-2 without data the sample says what goes there', (
    tester,
  ) async {
    await openSermon(tester);
    expect(sampled('Tema'), findsOneWidget);
    expect(sampled('Quién predica'), findsOneWidget);
    expect(
      inside(keyed('preacher-title'), find.text('Hermano')),
      findsOneWidget,
    );
  });

  testWidgets('053 RF-2 the title is chosen with the mouse', (tester) async {
    final app = await openSermon(tester);
    await tapAndSettle(tester, keyed('preacher-title'));
    await tapAndSettle(tester, keyed('preacher-title-womanPastor'));
    expect(keyed('preacher-title-sister'), findsNothing);
    expect(sampled('Quién predica'), findsOneWidget);
    await write(tester, 'sermon-preacher', 'Ana López');
    expect(sampled('Pastora Ana López'), findsOneWidget);
    await tapAndSettle(tester, keyed('project-sermon'));
    expect(app.live.liveFragment?.attribution, 'Pastora Ana López');

    await tapAndSettle(tester, keyed('preacher-title'));
    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();
    expect(keyed('preacher-title-sister'), findsNothing);
  });

  testWidgets('053 RF-2 the title is chosen with the keyboard', (tester) async {
    final app = await openSermon(tester);
    await tabTo(tester, keyed('preacher-title'));
    await tapKey(tester, enter);
    await tapKey(tester, LogicalKeyboardKey.escape);
    expect(keyed('preacher-title-sister'), findsNothing);
    await tapKey(tester, enter);
    await tapKey(tester, down);
    await tapKey(tester, enter);
    expect(app.service.plan.sermon.title, PreacherTitle.sister);
    expect(app.liveText, welcomeText);
  });

  testWidgets('053 RF-2 a name from before has no title until one is chosen', (
    tester,
  ) async {
    await openSermon(
      tester,
      plan: const ServicePlan(sermon: Sermon(preacher: 'Ana Ruiz')),
    );
    expect(inside(keyed('preacher-title'), find.text('Trato')), findsOneWidget);
    expect(sampled('Ana Ruiz'), findsOneWidget);
    await tapAndSettle(tester, keyed('preacher-title'));
    await tapAndSettle(tester, keyed('preacher-title-pastor'));
    expect(sampled('Pastor Ana Ruiz'), findsOneWidget);
  });
}
