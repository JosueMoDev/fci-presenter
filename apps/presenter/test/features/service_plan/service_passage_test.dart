import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

void main() {
  final picker = find.byType(PickerDialog);

  Finder verse(int number) => keyed('passage-verse-$number');

  Future<void> pressCommandL(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
  }

  Future<void> doubleClick(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  List<String> titles(ServiceApp app, ServiceSection section) => [
    for (final item in app.service.plan.itemsIn(section)) item.content.title,
  ];

  Future<ServiceApp> openAt(
    WidgetTester tester,
    ServiceStep step, {
    ServicePlan plan = const ServicePlan(),
  }) async {
    final app = ServiceApp(plan: plan);
    await app.open(tester);
    await openStep(tester, step);
    return app;
  }

  Future<void> chooseJohn3(WidgetTester tester) async {
    await tapAndSettle(tester, keyed('book-JHN'));
    await tapAndSettle(tester, keyed('chapter-3'));
  }

  Future<void> clickText(WidgetTester tester, String text) async {
    await tester.tapOnText(find.textRange.ofSubstring(text));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  ChapterText reader(WidgetTester tester) =>
      tester.widget<ChapterText>(find.byType(ChapterText));

  Future<ServiceApp> openLiveRange(WidgetTester tester) async {
    final app = await openAt(
      tester,
      ServiceStep.reading,
      plan: const ServicePlan().withReading(passageOfJohn('1-3')),
    );
    await tapAndSettle(tester, keyed('project-reading'));
    await tapAndSettle(tester, find.text('Juan 3:1-3 · ABC'));
    return app;
  }

  for (final (step, section) in [
    (ServiceStep.reading, ServiceSection.reading),
    (ServiceStep.sermon, ServiceSection.verses),
  ]) {
    testWidgets('CA-29 command L opens the picker in ${step.name}', (
      tester,
    ) async {
      final app = await openAt(tester, step);

      await pressCommandL(tester);
      expect(picker, findsOneWidget);
      expect(find.text('Elige un capítulo.'), findsOneWidget);
      await chooseJohn3(tester);
      await doubleClick(tester, verse(4));

      expect(picker, findsNothing);
      expect(titles(app, section), ['Juan 3:4 · ABC']);
    });
  }

  testWidgets('CA-29 in the other steps command L opens the Bible', (
    tester,
  ) async {
    await openAt(tester, ServiceStep.music);

    await pressCommandL(tester);

    expect(picker, findsOneWidget);
    expect(find.text('Elige un capítulo.'), findsNothing);
  });

  testWidgets('CA-30 the chosen chapter can be read', (tester) async {
    await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);

    expect(inside(picker, find.text('Un título')), findsOneWidget);
    for (final label in ['1', '2-3', '4']) {
      expect(
        inside(
          picker,
          find.textContaining('Juan 3, texto $label.', findRichText: true),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('CA-10 dragging marks every verse on the way', (tester) async {
    await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);

    for (final (from, over, to) in [(1, 2, 4), (4, 2, 1)]) {
      final mouse = await tester.startGesture(
        tester.getCenter(verse(from)),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveTo(tester.getCenter(verse(over)));
      await tester.pump();
      expect(
        find.text(from == 1 ? 'Juan 3:1-3' : 'Juan 3:2-4'),
        findsOneWidget,
      );
      await mouse.moveTo(tester.getCenter(verse(to)));
      await tester.pump();
      expect(find.text('Juan 3:1-4'), findsOneWidget);
      await mouse.up();
      await tester.pumpAndSettle();

      expect(picker, findsOneWidget);
      expect(find.text('Juan 3:1-4'), findsOneWidget);
    }
  });

  testWidgets('CA-10 dragging back makes the range smaller', (tester) async {
    await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);

    final mouse = await tester.startGesture(
      tester.getCenter(verse(1)),
      kind: PointerDeviceKind.mouse,
    );
    for (final number in [4, 1]) {
      await mouse.moveTo(tester.getCenter(verse(number)));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();

    expect(find.text('Juan 3:1'), findsOneWidget);
  });

  testWidgets('CA-10 command and click marks loose verses', (tester) async {
    await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);
    await tapAndSettle(tester, verse(1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tapAndSettle(tester, verse(4));
    expect(find.text('Juan 3:1,4'), findsOneWidget);
    await tapAndSettle(tester, verse(1));
    expect(find.text('Juan 3:4'), findsOneWidget);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  });

  testWidgets('CA-31 a double click confirms everything marked', (
    tester,
  ) async {
    final app = await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);

    await tapAndSettle(tester, verse(4));
    expect(picker, findsOneWidget);
    await doubleClick(tester, verse(1));

    expect(picker, findsNothing);
    expect(titles(app, ServiceSection.reading), ['Juan 3:1-4 · ABC']);
  });

  testWidgets('CA-31 a double click on a dragged range uses all of it', (
    tester,
  ) async {
    final app = await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);

    final mouse = await tester.startGesture(
      tester.getCenter(verse(1)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(verse(4)));
    await mouse.up();
    await tester.pumpAndSettle();
    await doubleClick(tester, verse(2));

    expect(picker, findsNothing);
    expect(titles(app, ServiceSection.reading), ['Juan 3:1-4 · ABC']);
  });

  testWidgets('CA-31 a shaky double click is still a double click', (
    tester,
  ) async {
    final app = await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);

    for (var time = 0; time < 2; time++) {
      final mouse = await tester.startGesture(
        tester.getBottomLeft(verse(1)) + const Offset(20, -2),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(0, 5));
      await mouse.moveBy(const Offset(0, -5));
      await mouse.up();
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.pumpAndSettle();

    expect(picker, findsNothing);
    expect(titles(app, ServiceSection.reading), ['Juan 3:1 · ABC']);
  });

  testWidgets('CA-10 command and drag adds to what is marked', (tester) async {
    await openAt(tester, ServiceStep.reading);
    await pressCommandL(tester);
    await chooseJohn3(tester);
    await tapAndSettle(tester, verse(1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    final mouse = await tester.startGesture(
      tester.getCenter(verse(4)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(tester.getCenter(verse(2)));
    await mouse.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();

    expect(find.text('Juan 3:1-4'), findsOneWidget);
  });

  testWidgets('CA-32 loose verses are the only ones projected', (tester) async {
    final app = await openAt(
      tester,
      ServiceStep.reading,
      plan: const ServicePlan().withReading(passageOfJohn('1,4')),
    );
    await tapAndSettle(tester, keyed('project-reading'));
    await tapAndSettle(tester, find.text('Juan 3:1,4 · ABC'));
    expect(reader(tester).liveRange?.label, '1,4');

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(app.liveText, 'Juan 3, texto 4.');
  });

  testWidgets('CA-32 the live range is marked and the arrows stay in it', (
    tester,
  ) async {
    final app = await openLiveRange(tester);
    expect(reader(tester).liveRange?.label, '1-3');

    for (var time = 0; time < 3; time++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(app.liveText, 'Juan 3, texto 2-3.');
    for (var time = 0; time < 3; time++) {
      await press(tester, LogicalKeyboardKey.arrowUp);
    }
    expect(app.liveText, 'Juan 3, texto 1.');
    expect(reader(tester).liveRange?.label, '1-3');
  });

  testWidgets('CA-32 a range opened from its row starts as a range', (
    tester,
  ) async {
    final app = await openAt(
      tester,
      ServiceStep.reading,
      plan: const ServicePlan().withReading(passageOfJohn('2-4')),
    );
    await tapAndSettle(tester, find.text('Juan 3:2-4 · ABC'));

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(app.liveText, 'Juan 3, texto 2-3.');
    expect(app.live.liveContent?.fragments, hasLength(2));
  });

  testWidgets('CA-33 only a click outside leaves the range', (tester) async {
    final app = await openLiveRange(tester);

    await clickText(tester, 'Juan 3, texto 2-3.');
    expect(app.liveText, 'Juan 3, texto 2-3.');
    expect(reader(tester).liveRange?.label, '1-3');

    await clickText(tester, 'Juan 3, texto 4.');
    expect(app.liveText, 'Juan 3, texto 4.');
    expect(reader(tester).liveRange, isNull);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(app.liveText, 'Juan 3, texto 2-3.');
  });

  Future<void> pressCommand(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(tester, key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
  }

  for (final key in [
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowUp,
  ]) {
    testWidgets('CA-37 command and ${key.keyLabel} releases the live range', (
      tester,
    ) async {
      final app = await openLiveRange(tester);
      await press(tester, LogicalKeyboardKey.arrowDown);
      final before = app.live.liveFragment;

      await pressCommand(tester, key);
      expect(app.live.liveFragment, before);
      expect(reader(tester).liveRange, isNull);

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(app.liveText, 'Juan 3, texto 4.');

      for (var time = 0; time < 2; time++) {
        await press(tester, LogicalKeyboardKey.arrowUp);
      }
      expect(app.liveText, 'Juan 3, texto 1.');
      await clickText(tester, 'Juan 3, texto 2-3.');
      expect(reader(tester).liveRange, isNull);
    });
  }

  testWidgets('CA-37 a range that is not live is released too', (tester) async {
    final app = await openAt(
      tester,
      ServiceStep.reading,
      plan: const ServicePlan().withReading(passageOfJohn('1-3')),
    );
    await tapAndSettle(tester, find.text('Juan 3:1-3 · ABC'));

    await pressCommand(tester, LogicalKeyboardKey.arrowDown);
    expect(app.liveText, welcomeText);

    await press(tester, LogicalKeyboardKey.enter);
    expect(app.liveText, 'Juan 3, texto 1.');
    expect(reader(tester).liveRange, isNull);
  });

  testWidgets('CA-37 projecting it again locks the range', (tester) async {
    final app = await openLiveRange(tester);
    await pressCommand(tester, LogicalKeyboardKey.arrowDown);
    expect(app.live.liveContent?.fragments, hasLength(3));

    await tapAndSettle(tester, find.text('Volver'));
    await tapAndSettle(tester, keyed('project-reading'));

    expect(app.live.liveContent?.fragments, hasLength(2));
  });

  testWidgets('CA-34 another version keeps the range', (tester) async {
    final app = await openLiveRange(tester);
    app.bible.versionsWithoutGroups.add('8');
    final bible = app.container.read(bibleProvider);

    await app.container
        .read(bibleProvider.notifier)
        .useVersion(bible.versions.last);
    await tester.pumpAndSettle();

    expect(app.live.liveFragment?.citation, 'Juan 3:1 · XYZ');
    expect(
      [
        for (final part
            in app.live.liveContent?.fragments ?? const <Fragment>[])
          part.text,
      ],
      ['Juan 3, texto 1.', 'Juan 3, texto 2.', 'Juan 3, texto 3.'],
    );
  });
}
