import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icons.dart';

import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

const Map<ServiceStep, String> _names = {
  ServiceStep.welcome: 'Bienvenida',
  ServiceStep.reading: 'Lectura inicial',
  ServiceStep.music: 'Alabanza',
  ServiceStep.sermon: 'Predicación',
  ServiceStep.announcements: 'Anuncios',
  ServiceStep.files: 'Archivos',
};

final ServicePlan _full = const ServicePlan(
  sermon: Sermon(topic: 'La fe', preacher: 'Ana Ruiz'),
).withReading(passageOfJohn('1')).add(praise.toProjectable()).add(sampleFile);

void main() {
  final back = keyed('service-back');
  final next = keyed('service-next');
  final check = lineIcon(LineIcons.check);

  bool isEnabled(WidgetTester tester, Finder button) =>
      tester.widget<ButtonStyleButton>(button).enabled;

  testWidgets('CA-01 the app opens in the first step of the service', (
    tester,
  ) async {
    await ServiceApp().open(tester);

    expect(find.text('Servicio del domingo 3 de enero'), findsOneWidget);
    expect(find.text('Paso 1 de 6'), findsOneWidget);
    expect(keyed('welcome-text'), findsOneWidget);
  });

  testWidgets('CA-07 back and next go through the six steps', (tester) async {
    await ServiceApp().open(tester);
    expect(isEnabled(tester, back), isFalse);

    for (var number = 2; number <= 6; number++) {
      await tapAndSettle(tester, next);
      expect(find.text('Paso $number de 6'), findsOneWidget);
    }
    expect(next, findsNothing);

    await tapAndSettle(tester, back);
    expect(find.text('Paso 5 de 6'), findsOneWidget);
  });

  testWidgets('CA-07 jumping keeps what was written and what is live', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    final live = app.live;
    await write(tester, 'welcome-text', 'Hola a todos');
    await openStep(tester, ServiceStep.sermon);
    await write(tester, 'sermon-topic', 'La fe');

    await openStep(tester, ServiceStep.announcements);
    await openStep(tester, ServiceStep.welcome);
    expect(
      inside(keyed('welcome-text'), find.text('Hola a todos')),
      findsOneWidget,
    );

    await openSection(tester, 'songs');
    await openSection(tester, 'service');
    await openStep(tester, ServiceStep.sermon);
    expect(inside(keyed('sermon-topic'), find.text('La fe')), findsOneWidget);
    expect(app.live, live);
  });

  testWidgets('CA-08 a new service shows numbers, names and a check', (
    tester,
  ) async {
    await ServiceApp().open(tester);

    for (final MapEntry(key: step, value: name) in _names.entries) {
      final isReady = step == ServiceStep.announcements;
      final circle = stepCircle(step);
      expect(inside(circle, find.text(name)), findsOneWidget);
      expect(inside(circle, find.byType(Text)), findsNWidgets(isReady ? 1 : 2));
      expect(inside(circle, check), isReady ? findsOneWidget : findsNothing);
      expect(
        inside(circle, find.text('${step.index + 1}')),
        isReady ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('CA-08 the active step shows its number even when ready', (
    tester,
  ) async {
    await ServiceApp(plan: _full).open(tester);

    for (final active in ServiceStep.values) {
      await openStep(tester, active);
      for (final step in ServiceStep.values) {
        expect(
          inside(stepCircle(step), check),
          step == active ? findsNothing : findsOneWidget,
        );
      }
      expect(
        inside(stepCircle(active), find.text('${active.index + 1}')),
        findsOneWidget,
      );
    }
  });

  testWidgets('CA-24 the steps are used with the keyboard', (tester) async {
    await ServiceApp().open(tester);

    bool hasFocus(Finder finder) {
      final focused = FocusManager.instance.primaryFocus?.context;
      return focused != null &&
          find
              .descendant(
                of: finder,
                matching: find.byElementPredicate(
                  (element) => element == focused,
                ),
                matchRoot: true,
              )
              .evaluate()
              .isNotEmpty;
    }

    Future<void> tabTo(Finder finder) async {
      for (var press = 0; press < 60 && !hasFocus(finder); press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(hasFocus(finder), isTrue);
    }

    for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
      await tabTo(stepCircle(ServiceStep.sermon));
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(find.text('Paso 4 de 6'), findsOneWidget);

      await tabTo(back);
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(find.text('Paso 3 de 6'), findsOneWidget);
    }
  });

  testWidgets('CA-25 the reader says number, name and state', (tester) async {
    final semantics = tester.ensureSemantics();
    await ServiceApp().open(tester);

    for (final label in [
      'Paso 1 de 6: Bienvenida, listo, paso actual',
      'Paso 2 de 6: Lectura inicial, pendiente',
      'Paso 5 de 6: Anuncios, listo',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('CA-28 the controls are 44 high', (tester) async {
    await ServiceApp(plan: _full).open(tester);
    final keys = {
      ServiceStep.welcome: ['service-back', 'service-next', 'project-welcome'],
      ServiceStep.reading: ['project-reading', 'change-reading'],
      ServiceStep.music: ['song-search', 'plan-music-0'],
      ServiceStep.sermon: [
        'sermon-topic',
        'sermon-preacher',
        'verse-search',
        'project-sermon',
      ],
      ServiceStep.announcements: [
        'announcement-kind-notice',
        'announcement-text',
        'add-announcement',
      ],
    };

    for (final MapEntry(key: step, value: names) in keys.entries) {
      await openStep(tester, step);
      for (final name in names) {
        expect(
          tester.getSize(keyed(name)).height,
          greaterThanOrEqualTo(44),
          reason: name,
        );
      }
    }
  });

  testWidgets('CA-28 in a small window the steps and the footer stay', (
    tester,
  ) async {
    for (final window in [const Size(1100, 620), const Size(800, 900)]) {
      await ServiceApp(plan: _full).open(tester, window: window);

      for (final step in ServiceStep.values) {
        await tester.tap(stepCircle(step));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(back.hitTestable(), findsOneWidget);
      }
    }
  });
}
