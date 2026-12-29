import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/widgets/projection_shortcuts.dart';

import '../../support/operator_panel.dart';

void main() {
  group('Arrows', () {
    final arrows = <LogicalKeyboardKey, String>{
      LogicalKeyboardKey.arrowDown: 'Doce, texto 6',
      LogicalKeyboardKey.arrowRight: 'Doce, texto 6',
      LogicalKeyboardKey.arrowUp: 'Doce, texto 4',
      LogicalKeyboardKey.arrowLeft: 'Doce, texto 4',
    };

    for (final MapEntry(key: arrow, value: expected) in arrows.entries) {
      testWidgets('CA-11 ${arrow.keyLabel} moves the live content', (
        tester,
      ) async {
        await pumpPanel(tester);
        await tapOn(tester, lineTile(5));
        await openContent(tester, shortSong);

        await press(tester, arrow);

        expect(liveText(tester), expected);
      });
    }
  });

  group('Line numbers', () {
    testWidgets('CA-12 an unambiguous number is projected at once', (
      tester,
    ) async {
      await pumpPanel(tester);

      await typeDigits(tester, '5');

      expect(liveText(tester), 'Doce, texto 5');
      expect(pendingNumber, findsNothing);
    });

    testWidgets('CA-12 numbers use the open content', (tester) async {
      await pumpPanel(tester);
      await tapOn(tester, lineTile(5));
      await openContent(tester, shortSong);

      await typeDigits(tester, '1');

      expect(liveText(tester), 'Tres, texto 1');
    });

    testWidgets('CA-13 an ambiguous number waits for Enter', (tester) async {
      await pumpPanel(tester);

      await typeDigits(tester, '1');
      expect(liveText(tester), isNull);
      expect(pendingNumber, findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      expect(liveText(tester), 'Doce, texto 1');
      expect(pendingNumber, findsNothing);
    });

    testWidgets('CA-13 an ambiguous number accepts another digit', (
      tester,
    ) async {
      await pumpPanel(tester);

      await typeDigits(tester, '12');

      expect(liveText(tester), 'Doce, texto 12');
      expect(pendingNumber, findsNothing);
    });

    testWidgets('CA-14 a missing number projects nothing', (tester) async {
      await pumpPanel(tester);
      await openContent(tester, shortSong);

      await typeDigits(tester, '904');

      expect(liveText(tester), isNull);
      expect(pendingNumber, findsNothing);
    });

    testWidgets('CA-14 a missing number keeps the pending one', (tester) async {
      await pumpPanel(tester);

      await typeDigits(tester, '15');
      expect(liveText(tester), isNull);
      expect(pendingNumber, findsOneWidget);

      await press(tester, LogicalKeyboardKey.enter);
      expect(liveText(tester), 'Doce, texto 1');
    });

    testWidgets('Enter without a pending number does nothing', (tester) async {
      await pumpPanel(tester);

      await press(tester, LogicalKeyboardKey.enter);

      expect(shownState(tester), const ProjectionState());
    });
  });

  group('Discarding the pending number', () {
    final actions = <String, Future<void> Function(WidgetTester)>{
      'Esc': (tester) => press(tester, LogicalKeyboardKey.escape),
      'an arrow': (tester) => press(tester, LogicalKeyboardKey.arrowDown),
      'T': (tester) => press(tester, LogicalKeyboardKey.keyT, character: 't'),
      'a click on a line': (tester) => tapOn(tester, lineTile(7)),
      'a click on a button': (tester) =>
          tapOn(tester, find.text('Pantalla negra')),
      'opening another content': (tester) => openContent(tester, shortSong),
    };

    for (final MapEntry(key: name, value: act) in actions.entries) {
      testWidgets('CA-15 $name discards it', (tester) async {
        await pumpPanel(tester);
        await typeDigits(tester, '1');
        expect(pendingNumber, findsOneWidget);

        await act(tester);
        expect(pendingNumber, findsNothing);
        final live = liveText(tester);

        await press(tester, LogicalKeyboardKey.enter);
        expect(liveText(tester), live);
        expect(live, isNot('Doce, texto 1'));
      });
    }

    testWidgets('CA-15 it expires 3 seconds after the last valid digit', (
      tester,
    ) async {
      await pumpPanel(tester);
      await typeDigits(tester, '1');

      await tester.pump(const Duration(milliseconds: 2900));
      expect(pendingNumber, findsOneWidget);
      await typeDigits(tester, '9');

      await tester.pump(const Duration(milliseconds: 200));
      expect(pendingNumber, findsNothing);
      expect(liveText(tester), isNull);
    });
  });

  testWidgets('CA-16 typing in a text field changes nothing live', (
    tester,
  ) async {
    await tester.pumpWidget(
      withSampleContents(
        const MaterialApp(
          home: Scaffold(
            body: ProjectionShortcuts(
              child: Column(children: [LiveProbe(), TextField()]),
            ),
          ),
        ),
      ),
    );
    ProviderScope.containerOf(tester.element(find.byType(LiveProbe)))
        .read(openContentProvider.notifier)
        .open(longSong);
    await typeDigits(tester, '5');
    expect(LiveProbe.stateIn(tester).liveFragment?.id, 'line-5');
    final before = LiveProbe.stateIn(tester);

    await tapOn(tester, find.byType(TextField));
    await typeDigits(tester, '7');
    await press(tester, LogicalKeyboardKey.keyT, character: 't');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);

    expect(LiveProbe.stateIn(tester), before);
  });

  group('After using a button with the mouse', () {
    for (final MapEntry(key: button, value: finder) in {
      'Anterior': find.byTooltip('Anterior'),
      'Siguiente': find.byTooltip('Siguiente'),
      'Solo fondo': find.text('Solo fondo'),
      'Pantalla negra': find.text('Pantalla negra'),
    }.entries) {
      testWidgets('CA-24 the keyboard still works after $button', (
        tester,
      ) async {
        await pumpPanel(tester);
        await tapOn(tester, lineTile(5));
        await tapOn(tester, finder);
        final afterClick = shownState(tester);

        await press(tester, LogicalKeyboardKey.enter);
        expect(shownState(tester), afterClick);

        await typeDigits(tester, '8');
        expect(liveText(tester), 'Doce, texto 8');
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(liveText(tester), 'Doce, texto 9');
        await press(tester, LogicalKeyboardKey.keyT, character: 't');
        expect(shownState(tester).mode, ProjectionMode.textHidden);
      });
    }
  });

  group('Modifiers and repeated keys', () {
    final modifiers = [
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
    ];

    for (final modifier in modifiers) {
      testWidgets('CA-25 ignores keys with ${modifier.keyLabel}', (
        tester,
      ) async {
        await pumpPanel(tester);
        await tapOn(tester, lineTile(5));
        final before = shownState(tester);

        await tester.sendKeyDownEvent(modifier);
        await press(tester, LogicalKeyboardKey.arrowDown);
        await press(tester, LogicalKeyboardKey.keyT, character: 't');
        await typeDigits(tester, '7');
        await tester.sendKeyUpEvent(modifier);
        await tester.pump();

        expect(shownState(tester), before);
      });
    }

    testWidgets('CA-25 holding an arrow moves only once', (tester) async {
      await pumpPanel(tester);
      await tapOn(tester, lineTile(5));

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(liveText(tester), 'Doce, texto 6');
    });
  });
}
