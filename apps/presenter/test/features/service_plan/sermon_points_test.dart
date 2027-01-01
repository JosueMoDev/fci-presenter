import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/service_app.dart';

const _sermon = Sermon(
  topic: 'La fe',
  preacher: 'Ana Ruiz',
  points: [
    SermonPoint(id: 'a', text: 'Creer', detail: 'Hebreos 11'),
    SermonPoint(id: 'b', text: 'Esperar'),
    SermonPoint(id: 'c', text: 'Actuar'),
  ],
);
const _side = Output(id: 'side', name: 'Lateral', width: 1920, height: 1080);

void main() {
  Future<ServiceApp> openSermon(
    WidgetTester tester, {
    Sermon sermon = _sermon,
    Size window = const Size(1440, 1400),
  }) async {
    final app = ServiceApp(
      plan: const ServicePlan()
          .add(passageOfJohn('1-3'))
          .copyWith(sermon: sermon),
    );
    await app.open(tester, window: window);
    await openStep(tester, ServiceStep.sermon);
    return app;
  }

  Finder row(int index) => keyed('point-$index');

  List<String> saved(ServiceApp app) => [
    for (final point in app.service.plan.sermon.points) point.text,
  ];

  Future<void> editFirst(WidgetTester tester) =>
      tapAndSettle(tester, inside(row(0), find.byTooltip('Corregir')));

  testWidgets('046 CA-01 CA-04 points are written with the mouse', (
    tester,
  ) async {
    final app = await openSermon(tester, sermon: const Sermon());
    final live = app.live;
    await write(tester, 'point-text', 'Creer');
    await tapAndSettle(tester, keyed('add-point'));
    await write(tester, 'point-text', '  ');
    await tapAndSettle(tester, keyed('add-point'));
    await write(tester, 'point-text', 'Esperar');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(saved(app), ['Creer', 'Esperar']);
    expect(
      tester.widget<TextField>(keyed('point-text')).controller?.text,
      isEmpty,
    );

    await editFirst(tester);
    await write(tester, 'point-edit-text', 'Creer siempre');
    await write(tester, 'point-edit-detail', 'Hebreos 11');
    await tapAndSettle(tester, keyed('point-edit-done'));
    expect(inside(row(0), find.text('Creer siempre')), findsOneWidget);
    expect(inside(row(0), find.text('Hebreos 11')), findsOneWidget);
    expect(app.service.plan.sermon.points.first.detail, 'Hebreos 11');

    await removeRow(tester, row(1));
    expect(saved(app), ['Creer siempre']);
    expect(app.live, live);
  });

  testWidgets('046 CA-02 several lines are pasted at once', (tester) async {
    final app = await openSermon(tester, sermon: const Sermon());
    await write(tester, 'point-text', '1. Creer\n2. Esperar\n\n• Actuar');
    expect(saved(app), ['Creer', 'Esperar', 'Actuar']);
    expect(
      tester.widget<TextField>(keyed('point-text')).controller?.text,
      isEmpty,
    );
    expect(app.liveText, welcomeText);
  });

  testWidgets('046 CA-01 CA-03 dragging changes the order and the number', (
    tester,
  ) async {
    final app = await openSermon(tester);
    final live = app.live;
    final gesture = await tester.startGesture(
      tester.getCenter(inside(row(0), find.text('Creer'))),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(saved(app), ['Esperar', 'Actuar', 'Creer']);
    expect(inside(row(2), find.text('3')), findsOneWidget);
    expect(inside(row(2), find.text('Creer')), findsOneWidget);
    expect(app.live, live);
  });

  testWidgets('046 CA-01 CA-05 everything works with the keyboard', (
    tester,
  ) async {
    final app = await openSermon(tester, sermon: const Sermon());
    await tabTo(tester, keyed('point-text'));
    for (final text in ['Creer', 'Esperar']) {
      tester.testTextInput.enterText(text);
      await tapKey(tester, enter, repeats: 2);
    }
    expect(saved(app), ['Creer', 'Esperar']);
    expect(isWriting(tester), isTrue);

    await tapKey(tester, down, holding: command);
    expectMarked(find.text('Creer'));
    await tapKey(tester, down, holding: option);
    expect(saved(app), ['Esperar', 'Creer']);
    expectMarked(find.text('Creer'));

    await tapKey(tester, enter);
    expect(keyed('point-edit-text'), findsOneWidget);
    expect(isWriting(tester), isTrue);
    tester.testTextInput.enterText('Creer hoy');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(keyed('point-edit-text'), findsNothing);
    expect(saved(app), ['Esperar', 'Creer hoy']);

    await tapKey(tester, enter, holding: option);
    expect(app.liveText, 'Creer hoy');
    await tapKey(tester, delete);
    expect(find.text('¿Quitar "Creer hoy"?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Quitar'));
    expect(saved(app), ['Esperar']);
    expect(app.live, const ProjectionState());
  });

  testWidgets('046 CA-01 the pencil takes the keyboard to the field', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await tabTo(tester, inside(row(0), find.byTooltip('Corregir')));
    await tapKey(tester, enter);
    expect(isWriting(tester), isTrue);
    tester.testTextInput.enterText('Creer hoy');
    await tester.pumpAndSettle();
    expect(saved(app).first, 'Creer hoy');
  });

  testWidgets('046 CA-05 a click projects one and the arrows go on', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(1));
    expect(app.liveText, 'Esperar');
    expect(app.live.liveFragment?.citation, 'Punto 2');
    expect(inside(row(1), find.text('En vivo')), findsOneWidget);
    expect(find.text('En vivo'), findsOneWidget);

    await tapKey(tester, down);
    expect(app.liveText, 'Actuar');
    expect(inside(row(2), find.text('En vivo')), findsOneWidget);
    await tapKey(tester, down);
    expect(app.liveText, 'Actuar');
    await tapKey(tester, up);
    await tapKey(tester, up);
    expect(app.liveText, 'Creer');
    expect(app.live.liveFragment?.attribution, 'Hebreos 11');
  });

  testWidgets('046 CA-04 changes wait, and the arrows follow the new list', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(0));
    final shown = app.live.liveFragment;

    await editFirst(tester);
    await write(tester, 'point-edit-text', 'Creer hoy');
    await tapAndSettle(tester, keyed('point-edit-done'));
    await write(tester, 'point-text', 'Amar\nServir');
    await removeRow(tester, row(1));
    expect(app.live.liveFragment, shown);
    expect(saved(app), ['Creer hoy', 'Actuar', 'Amar', 'Servir']);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    for (final text in ['Actuar', 'Amar', 'Servir']) {
      await tapKey(tester, down);
      expect(app.liveText, text);
    }
    for (final text in ['Amar', 'Actuar', 'Creer hoy']) {
      await tapKey(tester, up);
      expect(app.liveText, text);
    }
  });

  testWidgets('046 CA-04 a live point can be shown again once corrected', (
    tester,
  ) async {
    final app = await openSermon(tester);
    app.gateway.connect([hall]);
    await tester.pumpAndSettle();
    await app.container.read(outputsProvider.notifier).toggle(hall);
    await tester.pumpAndSettle();
    await projectRow(tester, row(0));
    expect(inside(row(0), find.byTooltip('Detener')), findsOneWidget);
    await editFirst(tester);
    await write(tester, 'point-edit-text', 'Creer hoy');
    await tapAndSettle(tester, keyed('point-edit-done'));
    expect(app.liveText, 'Creer');
    await tester.pump(const Duration(seconds: 1));
    await tapAndSettle(tester, inside(row(0), find.byTooltip('Detener')));
    expect(app.live, const ProjectionState());
    await projectRow(tester, row(0));
    expect(app.liveText, 'Creer hoy');
  });

  testWidgets('046 CA-07 a verse goes in between and the place is kept', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(1));
    await projectRow(tester, planRow(ServiceSection.verses, 0));
    expect(app.liveText, 'Juan 3, texto 1.');
    expect(inside(row(1), find.text('Último proyectado')), findsOneWidget);
    expect(find.text('Último proyectado'), findsOneWidget);
    await projectRow(tester, row(2));
    expect(app.liveText, 'Actuar');
    expect(find.text('Último proyectado'), findsNothing);
  });

  testWidgets('046 CA-05 a point goes to only one screen', (tester) async {
    final app = await openSermon(tester);
    app.gateway.connect([hall, _side]);
    await tester.pumpAndSettle();
    final outputs = app.container.read(outputsProvider.notifier);
    await outputs.toggle(hall);
    await outputs.toggle(_side);
    await tester.pumpAndSettle();
    final live = app.live;
    await tapAndSettle(tester, inside(row(1), find.byTooltip('Proyectar en…')));
    await tapAndSettle(tester, find.text('Lateral').last);
    if (find.text('Proyectar').evaluate().isNotEmpty) {
      await tapAndSettle(tester, find.text('Proyectar').last);
    }
    String? shown() => app.container
        .read(apartOutputsProvider)['side']
        ?.projection
        .liveFragment
        ?.text;
    expect(shown(), 'Esperar');
    expect(app.live, live);
    await write(tester, 'point-text', 'Amar');
    await tapAndSettle(tester, keyed('add-point'));
    final apart = app.container.read(apartOutputsProvider.notifier)
      ..next('side')
      ..next('side');
    await tester.pumpAndSettle();
    expect(shown(), 'Amar');
    apart.release('side');
    await tester.pumpAndSettle();
  });

  testWidgets('046 CA-08 they stay, leave with the service and come back', (
    tester,
  ) async {
    final app = await openSermon(tester);
    await projectRow(tester, row(1));
    final before = app.container;
    await app.open(tester);
    before.dispose();
    expect(app.liveText, 'Esperar');
    await openStep(tester, ServiceStep.sermon);
    expect(row(2), findsOneWidget);
    await app.service.finish();
    await app.service.recover();
    expect(saved(app), ['Creer', 'Esperar', 'Actuar']);
  });

  testWidgets('046 CA-09 without points the step is the one of always', (
    tester,
  ) async {
    final app = await openSermon(
      tester,
      sermon: const Sermon(topic: 'La fe', preacher: 'Ana'),
    );
    expect(row(0), findsNothing);
    await tapAndSettle(tester, keyed('project-sermon'));
    expect(app.liveText, 'La fe');
    await projectRow(tester, planRow(ServiceSection.verses, 0));
    expect(app.liveText, 'Juan 3, texto 1.');
    app.container.read(projectionProvider.notifier).clear();
  });

  testWidgets('046 CA-01 the editor fits in the smallest window', (
    tester,
  ) async {
    await openSermon(tester, window: const Size(800, 700));
    await editFirst(tester);
    expect(keyed('point-edit-detail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
