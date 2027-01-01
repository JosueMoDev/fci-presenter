import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

import '../../support/marks.dart';
import '../../support/service_app.dart';

const _sermon = Sermon(
  topic: 'La fe',
  points: [
    SermonPoint(id: 'a', text: 'Creer', subpoints: [StyledText('sin ver')]),
    SermonPoint(id: 'b', text: 'Esperar'),
    SermonPoint(id: 'c', text: 'Actuar'),
  ],
);

void main() {
  Future<ServiceApp> openWindow(
    WidgetTester tester, {
    Sermon sermon = _sermon,
    Size window = const Size(1440, 1000),
  }) async {
    final app = ServiceApp(
      plan: const ServicePlan()
          .add(passageOfJohn('1-3'))
          .copyWith(sermon: sermon),
    );
    await app.open(tester, window: window);
    await openStep(tester, ServiceStep.sermon);
    await tapAndSettle(
      tester,
      keyed(sermon.points.isEmpty ? 'write-points' : 'edit-points'),
    );
    return app;
  }

  Finder line(int index) => keyed('written-line-$index');

  TextEditingController controllerOf(WidgetTester tester, int index) =>
      tester.widget<TextField>(line(index)).controller ??
      TextEditingController();

  List<String> written(WidgetTester tester) => [
    for (var index = 0; line(index).evaluate().isNotEmpty; index++)
      controllerOf(tester, index).text,
  ];

  List<String> saved(ServiceApp app) => [
    for (final point in app.service.plan.sermon.points) ...[
      point.text,
      for (final subpoint in point.subpoints) '- ${subpoint.text}',
    ],
  ];

  bool isWritingIn(WidgetTester tester, int index) =>
      tester.widget<TextField>(line(index)).focusNode?.hasFocus ?? false;

  Future<void> select(
    WidgetTester tester,
    int index,
    int start, [
    int? end,
  ]) async {
    await tapAndSettle(tester, line(index));
    controllerOf(tester, index).selection = TextSelection(
      baseOffset: start,
      extentOffset: end ?? start,
    );
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tapAndSettle(tester, keyed('save-points'));

  Future<void> press(WidgetTester tester, String tooltip) =>
      tapAndSettle(tester, find.byTooltip(tooltip));

  bool isOn(WidgetTester tester, String tooltip) =>
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip(tooltip),
              matching: find.byType(IconButton),
            ),
          )
          .isSelected ??
      false;

  Finder sampled(String text) =>
      inside(keyed('points-sample'), find.text(text, findRichText: true));

  Finder count(String text) => inside(find.byType(Dialog), find.text(text));

  testWidgets('053 RF-3 RF-4 points are written one under the other', (
    tester,
  ) async {
    final app = await openWindow(tester, sermon: const Sermon());
    expect(isWritingIn(tester, 0), isTrue);
    expect(count('Sin puntos'), findsOneWidget);
    await tester.enterText(line(0), 'Creer');
    await tapKey(tester, enter);
    expect(isWritingIn(tester, 1), isTrue);
    await tester.enterText(line(1), 'sin ver');
    await tapKey(tester, LogicalKeyboardKey.tab);
    await tapKey(tester, enter);
    await tapKey(tester, enter);
    await tester.enterText(line(2), 'Esperar');
    await tapKey(tester, enter);
    expect(written(tester), ['Creer', 'sin ver', 'Esperar', '']);
    expect(count('2 puntos'), findsOneWidget);
    expect(app.service.plan.sermon.points, isEmpty);

    await save(tester);
    expect(saved(app), ['Creer', '- sin ver', 'Esperar']);
    expect(keyed('write-points'), findsNothing);
    expect(keyed('edit-points'), findsOneWidget);
    expect(app.liveText, welcomeText);
  });

  testWidgets('053 RF-4 a list from WhatsApp is pasted without its numbers', (
    tester,
  ) async {
    final app = await openWindow(tester, sermon: const Sermon());
    await tester.enterText(
      line(0),
      '1. Creer\n- sin ver\n\n2) Esperar\n3. Actuar',
    );
    await tester.pumpAndSettle();
    expect(written(tester), ['Creer', 'sin ver', 'Esperar', 'Actuar']);
    expect(isWritingIn(tester, 3), isTrue);
    await save(tester);
    expect(saved(app), ['Creer', '- sin ver', 'Esperar', 'Actuar']);
  });

  testWidgets('053 RF-4 a line break typed by the system is a new point', (
    tester,
  ) async {
    await openWindow(tester, sermon: const Sermon());
    await tester.enterText(line(0), 'Creer');
    await tester.enterText(line(0), 'Creer\n');
    await tester.pumpAndSettle();
    expect(written(tester), ['Creer', '']);
  });

  testWidgets('053 RF-4 a format goes on, lights its button and goes off', (
    tester,
  ) async {
    final app = await openWindow(tester);
    await select(tester, 2, 0, 4);
    expect(isOn(tester, 'Resaltar'), isFalse);
    await press(tester, 'Resaltar');
    expect(isOn(tester, 'Resaltar'), isTrue);
    expect(isWritingIn(tester, 2), isTrue);
    await tapKey(tester, LogicalKeyboardKey.keyB, holding: command);
    expect(isOn(tester, 'Negrita'), isTrue);
    await tapKey(tester, LogicalKeyboardKey.keyI, holding: command);
    expect(isOn(tester, 'Cursiva'), isTrue);
    await press(tester, 'Resaltar');
    expect(isOn(tester, 'Resaltar'), isFalse);
    await select(tester, 2, 6);
    expect(isOn(tester, 'Negrita'), isFalse);
    await save(tester);
    expect(app.service.plan.sermon.points[1].marks, const [
      TextMark(format: TextFormat.bold, start: 0, end: 4),
      TextMark(format: TextFormat.italic, start: 0, end: 4),
    ]);
  });

  testWidgets('053 RF-4 a format chosen before writing is used', (
    tester,
  ) async {
    final app = await openWindow(tester);
    await select(tester, 2, 7);
    for (final isBold in [true, false, true]) {
      await press(tester, 'Negrita');
      expect(isOn(tester, 'Negrita'), isBold);
    }
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'Esperar!',
        selection: TextSelection.collapsed(offset: 8),
      ),
    );
    await tester.pumpAndSettle();
    await save(tester);
    expect(app.service.plan.sermon.points[1].marks, const [
      TextMark(format: TextFormat.bold, start: 7, end: 8),
    ]);
  });

  testWidgets('053 RF-4 subpoints with the button, Tab and Shift Tab', (
    tester,
  ) async {
    final app = await openWindow(tester);
    TextButton button() => tester.widget<TextButton>(keyed('toggle-subpoint'));
    await select(tester, 0, 0);
    expect(button().onPressed, isNull);
    await tapKey(tester, LogicalKeyboardKey.tab);
    await select(tester, 2, 0);
    await tapAndSettle(tester, keyed('toggle-subpoint'));
    await select(tester, 1, 0);
    await tapKey(
      tester,
      LogicalKeyboardKey.tab,
      holding: LogicalKeyboardKey.shiftLeft,
    );
    expect(count('3 puntos'), findsOneWidget);
    await save(tester);
    expect(saved(app), ['Creer', 'sin ver', '- Esperar', 'Actuar']);
  });

  testWidgets('053 RF-4 the arrows carry a point with its subpoints', (
    tester,
  ) async {
    final app = await openWindow(tester);
    await select(tester, 0, 0);
    await press(tester, 'Bajar');
    expect(written(tester), ['Esperar', 'Creer', 'sin ver', 'Actuar']);
    expect(isWritingIn(tester, 1), isTrue);
    await press(tester, 'Bajar');
    await press(tester, 'Subir');
    await save(tester);
    expect(saved(app), ['Esperar', 'Creer', '- sin ver', 'Actuar']);
  });

  testWidgets('053 RF-4 the keyboard goes through the lines', (tester) async {
    await openWindow(tester);
    await select(tester, 0, 5);
    await tapKey(tester, down);
    expect(isWritingIn(tester, 1), isTrue);
    await tapKey(tester, up);
    expect(isWritingIn(tester, 0), isTrue);
    await tapKey(tester, up);
    expect(isWritingIn(tester, 0), isTrue);
    await select(tester, 0, 5);
    await tapKey(tester, LogicalKeyboardKey.arrowRight);
    expect(isWritingIn(tester, 1), isTrue);
    await tapKey(tester, LogicalKeyboardKey.arrowLeft);
    expect(isWritingIn(tester, 0), isTrue);

    await select(tester, 2, 0);
    await tapKey(tester, LogicalKeyboardKey.backspace);
    expect(written(tester), ['Creer', 'sin verEsperar', 'Actuar']);
    await select(tester, 1, 14);
    await tapKey(tester, LogicalKeyboardKey.delete);
    expect(written(tester), ['Creer', 'sin verEsperarActuar']);
  });

  testWidgets('053 RF-4 Escape and a click outside never close it', (
    tester,
  ) async {
    final app = await openWindow(tester);
    await tester.enterText(line(2), 'Otra cosa');
    await tapKey(tester, LogicalKeyboardKey.escape);
    expect(
      tester.widget<OutlinedButton>(keyed('cancel-points')).focusNode?.hasFocus,
      isTrue,
    );
    await tapKey(tester, LogicalKeyboardKey.escape);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(keyed('save-points'), findsOneWidget);

    await tapAndSettle(tester, keyed('cancel-points'));
    expect(keyed('save-points'), findsNothing);
    expect(saved(app), ['Creer', '- sin ver', 'Esperar', 'Actuar']);
    expect(
      tester.widget<TextButton>(keyed('edit-points')).focusNode?.hasFocus,
      isTrue,
    );
  });

  testWidgets('053 RF-4 a click on a point opens it there', (tester) async {
    await openWindow(tester);
    await tapAndSettle(tester, keyed('cancel-points'));
    await tapAndSettle(tester, inside(keyed('point-1'), find.text('Esperar')));
    expect(isWritingIn(tester, 2), isTrue);
  });

  testWidgets('053 RF-5 the sample follows the cursor and its arrows', (
    tester,
  ) async {
    await openWindow(tester);
    expect(find.text('Punto 1 de 3'), findsOneWidget);
    await select(tester, 2, 0);
    expect(find.text('Punto 2 de 3'), findsOneWidget);
    await tester.enterText(line(2), 'Esperar hoy');
    await tester.pumpAndSettle();
    expect(sampled('Esperar hoy'), findsOneWidget);
    expect(sampled('Actuar'), findsNothing);

    await press(tester, 'Punto siguiente');
    expect(find.text('Punto 3 de 3'), findsOneWidget);
    expect(sampled('Actuar'), findsOneWidget);
    await press(tester, 'Punto anterior');
    await press(tester, 'Punto anterior');
    expect(find.text('Punto 1 de 3'), findsOneWidget);

    await tapAndSettle(tester, keyed('points-mode-together'));
    expect(find.byTooltip('Punto siguiente'), findsNothing);
    expect(sampled('Creer'), findsOneWidget);
    expect(sampled('Actuar'), findsOneWidget);
    await tapAndSettle(tester, keyed('points-mode-oneByOne'));
    expect(sampled('Actuar'), findsNothing);
  });

  testWidgets('053 RF-4 RF-6 what is live changes only on saving', (
    tester,
  ) async {
    final app = await openWindow(tester);
    await tapAndSettle(tester, keyed('cancel-points'));
    await projectRow(tester, keyed('point-1'));
    final live = app.live;
    await tapAndSettle(tester, keyed('edit-points'));
    await tester.enterText(line(2), 'Esperar hoy');
    await tapAndSettle(tester, keyed('points-mode-oneByOne'));
    expect(app.live, live);
    await save(tester);
    expect(app.liveText, 'Esperar hoy');
    expect(app.live.liveFragment?.points?.points, hasLength(1));
    expect(app.service.plan.sermon.pointsMode, PointsMode.oneByOne);

    await tapAndSettle(tester, keyed('edit-points'));
    await select(tester, 2, 0);
    await tester.enterText(line(2), '');
    await save(tester);
    expect(app.liveText, 'Esperar hoy');
    app.container.read(projectionProvider.notifier).next();
    await tester.pumpAndSettle();
    expect(app.liveText, 'Actuar');
  });

  testWidgets('053 RF-7 a citation is offered and added on saving', (
    tester,
  ) async {
    final app = await openWindow(tester);
    Finder notice(String text) => find.text(text, findRichText: true);
    List<String> verses() => [
      for (final item in app.service.plan.itemsIn(ServiceSection.verses))
        item.content.title,
    ];
    await tester.enterText(
      line(1),
      'Juan 3:2, Juan 3:9, genesis 1:1-3, Marcos 2:4, Juan 4:4',
    );
    await tester.pumpAndSettle();
    expect(find.text('Agregar a versículos'), findsNWidgets(2));
    expect(notice('Génesis 1:1-3 está en tus puntos'), findsOneWidget);
    expect(notice('Marcos 2:4 está en tus puntos'), findsOneWidget);

    await tapAndSettle(tester, find.text('Agregar a versículos').first);
    expect(notice('Juan 4:4 está en tus puntos'), findsOneWidget);
    expect(verses(), ['Juan 3:1-3 · ABC']);
    await tapAndSettle(tester, find.text('Agregar a versículos').first);
    expect(notice('Génesis 1:1-3 se agregará al guardar'), findsOneWidget);
    await save(tester);
    expect(verses(), [
      'Juan 3:1-3 · ABC',
      'Génesis 1:1-3 · ABC',
      'Marcos 2:4 · ABC',
    ]);

    await tapAndSettle(tester, keyed('edit-points'));
    expect(find.text('Agregar a versículos'), findsOneWidget);
  });

  testWidgets('053 RF-7 without a Bible nothing is offered', (tester) async {
    final app = ServiceApp(plan: const ServicePlan(sermon: _sermon));
    app.bible.failure = BibleFailure.unavailable;
    await app.open(tester);
    await openStep(tester, ServiceStep.sermon);
    await tapAndSettle(tester, keyed('edit-points'));
    await tester.enterText(line(1), 'Juan 3:4');
    await tester.pumpAndSettle();
    expect(find.text('Agregar a versículos'), findsNothing);
  });

  for (final window in const [Size(1100, 620), Size(800, 700)]) {
    testWidgets('053 the window fits in $window', (tester) async {
      await openWindow(tester, window: window);
      expect(tester.takeException(), isNull);
      final save = tester.getRect(keyed('save-points'));
      expect(save.bottom, lessThanOrEqualTo(window.height));
      await tester.ensureVisible(keyed('points-mode-together'));
      await tapAndSettle(tester, keyed('points-mode-together'));
      expect(find.byTooltip('Punto siguiente'), findsNothing);
    });
  }
}
