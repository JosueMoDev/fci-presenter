import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/focus.dart';
import '../../support/marks.dart';
import '../../support/service_app.dart';

const _some = Visitors(names: ['Ana', 'Luis']);

void main() {
  final row = keyed('plan-visitors');
  final pause = find.byTooltip('Pausar los textos (Espacio)');
  final resume = find.byTooltip('Seguir con los textos (Espacio)');

  Future<ServiceApp> openVisitors(
    WidgetTester tester, {
    Visitors visitors = const Visitors(),
    Size window = const Size(1440, 1400),
    bool isOpen = true,
  }) async {
    final app = ServiceApp(plan: ServicePlan(visitors: visitors));
    await app.open(tester, window: window);
    await openStep(tester, ServiceStep.announcements);
    if (isOpen) {
      await tapAndSettle(tester, find.text('Bienvenidas y listas'));
    }
    return app;
  }

  List<String> names(ServiceApp app) => app.service.plan.visitors.names;

  testWidgets('047 CA-01 names are added one by one or pasted', (tester) async {
    final app = await openVisitors(tester);
    final live = app.live;
    await write(tester, 'visitor-text', 'Ana');
    await tapAndSettle(tester, keyed('add-visitor'));
    await write(tester, 'visitor-text', 'Luis, Familia Pérez\nana\nEva');
    expect(names(app), ['Ana', 'Luis', 'Familia Pérez', 'Eva']);
    expect(inside(row, find.text('4 textos, 5 pantallas')), findsOneWidget);

    await write(tester, 'visitor-text', 'ANA');
    await tapAndSettle(tester, keyed('add-visitor'));
    expect(find.text('Ese texto ya está en la lista.'), findsOneWidget);
    expect(names(app), hasLength(4));
    await write(tester, 'visitor-text', 'B');
    expect(find.text('Ese texto ya está en la lista.'), findsNothing);
    expect(app.live, live);
  });

  testWidgets('047 CA-02 changes wait until it is projected again', (
    tester,
  ) async {
    final app = await openVisitors(tester, visitors: _some);
    await projectRow(tester, row);
    await tapAndSettle(tester, pause);
    final live = app.live;
    expect(app.liveText, '¡Bienvenidos!');
    expect(live.liveFragment?.names, ['Ana']);
    expect(inside(row, find.text('En vivo')), findsOneWidget);

    await tapAndSettle(tester, find.text('Ana'));
    await write(tester, 'visitor-edit', 'Ana Ruiz');
    await tapAndSettle(tester, keyed('visitor-edit-done'));
    expect(keyed('visitor-edit'), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Quitar a Luis'));
    await write(tester, 'visitor-text', 'Eva\n');
    await write(tester, 'visitors-message', 'Qué alegría verlos');
    await write(tester, 'visitors-message', ' ');
    expect(names(app), ['Ana Ruiz', 'Eva']);
    expect(app.live, live);

    await tapAndSettle(tester, inside(row, find.byTooltip('Detener')));
    expect(app.live, const ProjectionState());
    await projectRow(tester, row);
    expect(app.liveText, 'Qué alegría verlos');
    expect(app.live.liveFragment?.names, ['Ana Ruiz']);
  });

  testWidgets('047 CA-04 the arrows pass from one page to another', (
    tester,
  ) async {
    final app = await openVisitors(
      tester,
      isOpen: false,
      visitors: Visitors(names: [for (var i = 0; i < 40; i++) 'Visita $i']),
    );
    expect(find.text('40 textos, 15 pantallas'), findsOneWidget);
    await projectRow(tester, row);
    final seen = [...?app.live.liveFragment?.names];
    for (var page = 1; page < 15; page++) {
      await tapKey(tester, down);
      seen.addAll([...?app.live.liveFragment?.names]);
    }
    expect(seen, names(app));
    expect(app.live.liveFragment?.names, isEmpty);
    expect(app.liveText, '¡Bienvenidos!');
  });

  testWidgets('047 CA-11 they pass alone every three seconds', (tester) async {
    final app = await openVisitors(
      tester,
      isOpen: false,
      visitors: const Visitors(names: ['Ana', 'Luis', 'Eva']),
    );
    List<String>? shown() => app.live.liveFragment?.names;
    Future<void> wait(int milliseconds) async {
      await tester.pump(Duration(milliseconds: milliseconds));
      await tester.pump();
    }

    await tester.tap(inside(row, find.byTooltip('Proyectar')));
    await tester.pump();
    expect(shown(), ['Ana']);
    await wait(2900);
    expect(shown(), ['Ana']);
    await wait(200);
    expect(shown(), ['Luis']);

    await wait(2000);
    await tester.sendKeyEvent(up);
    await tester.pump();
    expect(shown(), ['Ana']);
    await wait(2900);
    expect(shown(), ['Ana']);
    await wait(200);
    expect(shown(), ['Luis']);

    await tester.tap(pause);
    await wait(9000);
    expect(shown(), ['Luis']);
    await tester.sendKeyEvent(down);
    await tester.pump();
    expect(shown(), ['Eva']);
    await wait(9000);
    expect(shown(), ['Eva']);
    await tester.tap(resume);
    await wait(3100);
    expect(shown(), isEmpty);
    await wait(9000);
    expect(shown(), isEmpty);
    expect(resume, findsOneWidget);
  });

  testWidgets('047 CA-12 a button changes between automatic and manual', (
    tester,
  ) async {
    final app = await openVisitors(
      tester,
      visitors: const Visitors(names: ['Ana', 'Luis', 'Eva']),
    );
    final live = app.live;
    final manual = keyed('visitors-pace-manual');
    final automatic = keyed('visitors-pace-auto');
    List<String>? shown() => app.live.liveFragment?.names;
    Future<void> wait(int seconds) async {
      await tester.pump(Duration(seconds: seconds));
      await tester.pump();
    }

    await tapAndSettle(tester, manual);
    expect(app.service.plan.visitors.passesAlone, isFalse);
    expect(app.live, live);
    await projectRow(tester, row);
    await wait(9);
    expect(shown(), ['Ana']);
    expect(pause, findsNothing);
    expect(resume, findsNothing);

    await tester.tap(automatic);
    await tester.pump();
    expect(shown(), ['Ana']);
    expect(pause, findsOneWidget);
    await wait(3);
    expect(shown(), ['Luis']);

    await tester.tap(manual);
    await wait(9);
    expect(shown(), ['Luis']);
    await tapAndSettle(tester, find.byTooltip('Siguiente'));
    expect(shown(), ['Eva']);

    final before = app.container;
    await app.open(tester);
    before.dispose();
    expect(app.service.plan.visitors.passesAlone, isFalse);
  });

  testWidgets('047 CA-11 stopping it also stops the names', (tester) async {
    final app = await openVisitors(tester, isOpen: false, visitors: _some);
    await projectRow(tester, row);
    await tester.pump(const Duration(seconds: 1));
    await tapAndSettle(tester, inside(row, find.byTooltip('Detener')));
    await tester.pump(const Duration(seconds: 9));
    expect(app.live, const ProjectionState());
    expect(pause, findsNothing);
  });

  testWidgets('047 CA-07 without names it explains and does not project', (
    tester,
  ) async {
    final app = await openVisitors(tester, isOpen: false);
    final live = app.live;
    expect(
      inside(row, find.text('Escribe un texto para proyectar')),
      findsOneWidget,
    );
    expect(inside(row, find.byTooltip('Proyectar')), findsNothing);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, down, holding: command);
    expectMarked(row);
    await tapKey(tester, enter, holding: option);
    expect(app.live, live);
    expect(keyed('visitor-text'), findsOneWidget);
  });

  testWidgets('047 CA-08 the names come back after finishing by mistake', (
    tester,
  ) async {
    final app = await openVisitors(
      tester,
      visitors: _some.copyWith(message: 'Hola'),
    );
    await projectRow(tester, row);
    final before = app.container;
    await app.open(tester);
    before.dispose();
    expect(app.live.liveFragment?.names, ['Ana']);

    final service = app.container.read(servicePlanProvider.notifier);
    await service.finish();
    await tester.pumpAndSettle();
    expect(app.live, const ProjectionState());
    expect(app.service.plan.visitors, const Visitors(message: 'Hola'));
    await service.recover();
    await tester.pumpAndSettle();
    expect(names(app), ['Ana', 'Luis']);
  });

  testWidgets('047 the keyboard is enough', (tester) async {
    final app = await openVisitors(tester, isOpen: false);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, enter);
    await tabTo(tester, keyed('visitor-text'));
    for (final name in ['Ana', 'Luis']) {
      tester.testTextInput.enterText(name);
      await tapKey(tester, enter);
    }
    expect(names(app), ['Ana', 'Luis']);
    await tabTo(tester, find.widgetWithText(TextButton, 'Ana'));
    await tapKey(tester, enter);
    tester.testTextInput.enterText('Ana Ruiz');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(names(app), ['Ana Ruiz', 'Luis']);
    await tapKey(tester, LogicalKeyboardKey.escape);
    await tapKey(tester, down, holding: command);
    if (markOn(row).evaluate().isEmpty) {
      await tapKey(tester, down, holding: command);
    }
    await tapKey(tester, enter, holding: option);
    expect(app.live.liveFragment?.names, ['Ana Ruiz']);
  });

  testWidgets('047 forty names fit in the smallest window', (tester) async {
    await openVisitors(
      tester,
      window: const Size(800, 700),
      visitors: Visitors(
        names: [for (var i = 0; i < 40; i++) 'Familia Hernández López $i'],
      ),
    );
    expect(keyed('visitor-39'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
