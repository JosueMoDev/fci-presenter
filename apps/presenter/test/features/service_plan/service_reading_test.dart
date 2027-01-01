import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

void main() {
  final picker = find.byType(PickerDialog);
  final confirm = keyed('passage-confirm');

  Finder verse(int number) => keyed('passage-verse-$number');

  bool canConfirm(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(confirm).enabled;

  String? readingOf(ServiceApp app) => app.service.plan
      .itemsIn(ServiceSection.reading)
      .firstOrNull
      ?.content
      .title;

  Future<ServiceApp> openVersesOfJohn(
    WidgetTester tester, {
    ServicePlan plan = const ServicePlan(),
    String opener = 'reading-search',
  }) async {
    final app = ServiceApp(plan: plan);
    await app.open(tester);
    await openStep(tester, ServiceStep.reading);
    await tapAndSettle(tester, keyed(opener));
    await tapAndSettle(tester, keyed('book-JHN'));
    await tapAndSettle(tester, keyed('chapter-3'));
    return app;
  }

  testWidgets('CA-09 choosing a reading does not project it', (tester) async {
    final app = await openVersesOfJohn(tester);
    final live = app.live;
    final chapter = app.container.read(bibleProvider).chapter;

    await tapAndSettle(tester, verse(1));
    expect(find.text('Usar como lectura'), findsOneWidget);
    await tapAndSettle(tester, confirm);

    expect(picker, findsNothing);
    expect(readingOf(app), 'Juan 3:1 · ABC');
    expect(find.text('Juan 3:1 · ABC'), findsOneWidget);
    expect(find.text('Juan 3, texto 1.'), findsOneWidget);
    expect(app.live, live);
    expect(app.container.read(bibleProvider).chapter, chapter);
  });

  testWidgets('CA-09 changing it replaces the previous one', (tester) async {
    final app = await openVersesOfJohn(
      tester,
      plan: const ServicePlan().withReading(passageOfJohn('1')),
      opener: 'change-reading',
    );
    await tapAndSettle(tester, verse(4));
    await tapAndSettle(tester, confirm);

    expect(readingOf(app), 'Juan 3:4 · ABC');
    expect(app.service.plan.items, hasLength(1));
  });

  testWidgets('CA-10 a range is chosen from any end', (tester) async {
    await openVersesOfJohn(tester);

    for (final (first, last) in [(1, 4), (4, 1)]) {
      await tapAndSettle(tester, verse(first));
      expect(find.text('Juan 3:$first'), findsOneWidget);
      await tapAndSettle(tester, verse(last));
      expect(find.text('Juan 3:1-4'), findsOneWidget);
    }

    await tapAndSettle(tester, verse(2));
    expect(find.text('Juan 3:2-3'), findsOneWidget);
  });

  testWidgets('CA-10 without a selection it cannot be confirmed', (
    tester,
  ) async {
    await openVersesOfJohn(tester);
    expect(canConfirm(tester), isFalse);

    await tapAndSettle(tester, verse(1));
    expect(canConfirm(tester), isTrue);

    await tapAndSettle(tester, keyed('passage-chapters'));
    expect(keyed('chapter-21'), findsOneWidget);
    await tapAndSettle(tester, keyed('chapter-2'));
    expect(canConfirm(tester), isFalse);
  });

  testWidgets('CA-11 closing without confirming changes nothing', (
    tester,
  ) async {
    final plan = const ServicePlan().withReading(passageOfJohn('1'));
    final app = await openVersesOfJohn(
      tester,
      plan: plan,
      opener: 'change-reading',
    );
    final live = app.live;
    await tapAndSettle(tester, verse(4));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(picker, findsNothing);
    expect(app.service.plan, plan);
    expect(app.live, live);
    expect(
      Focus.of(
        tester.element(inside(keyed('change-reading'), find.byType(Text))),
      ).hasFocus,
      isTrue,
    );
  });

  testWidgets('CA-24 the picker is used only with the keyboard', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    await openStep(tester, ServiceStep.reading);
    await tapAndSettle(tester, keyed('reading-search'));

    tester.testTextInput.enterText('juan 3');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.enter,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
    expect(find.text('Juan 3:1-3'), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();

    expect(readingOf(app), 'Juan 3:1-3 · ABC');
  });

  testWidgets('CA-21 the reading projects verse by verse and stops', (
    tester,
  ) async {
    final app = ServiceApp(
      plan: const ServicePlan().withReading(passageOfJohn('1-3')),
    );
    await app.open(tester);
    await openStep(tester, ServiceStep.reading);

    await tapAndSettle(tester, keyed('project-reading'));
    expect(app.liveText, 'Juan 3, texto 1.');
    expect(inside(keyed('reading-card'), find.text('En vivo')), findsOneWidget);

    for (var time = 0; time < 3; time++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(app.liveText, 'Juan 3, texto 2-3.');
  });

  testWidgets('CA-09 a reading that cannot be read is explained', (
    tester,
  ) async {
    final app = ServiceApp(
      plan: const ServicePlan().withReading(passageOfJohn('1')),
    );
    app.bible.failure = BibleFailure.unavailable;
    await app.open(tester);
    await openStep(tester, ServiceStep.reading);

    await tapAndSettle(tester, keyed('project-reading'));

    expect(app.liveText, welcomeText);
    expect(find.textContaining('No se pudo leer la Biblia'), findsWidgets);
    expect(find.text('Juan 3:1 · ABC'), findsOneWidget);
  });

  testWidgets('CA-27 from the Bible the picker opens the chapter', (
    tester,
  ) async {
    final app = ServiceApp();
    await app.open(tester);
    await openSection(tester, 'bible');
    await tapAndSettle(
      tester,
      find.widgetWithText(OutlinedButton, 'Génesis 1'),
    );
    await tapAndSettle(tester, keyed('book-JHN'));
    await tapAndSettle(tester, keyed('chapter-3'));

    expect(picker, findsNothing);
    expect(app.container.read(bibleProvider).chapter?.title, 'Juan 3');
    expect(app.service.plan.items, isEmpty);
  });
}
