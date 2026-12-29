import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/operator_panel.dart';

List<int> _highlightedLines(WidgetTester tester, int lineCount) => [
  for (var number = 1; number <= lineCount; number++)
    if (tester.widget<ListTile>(lineTile(number)).selected) number,
];

void main() {
  testWidgets('CA-08 shows every fragment numbered from 1', (tester) async {
    await pumpPanel(tester);

    for (final (index, fragment) in longSong.fragments.indexed) {
      final tile = lineTile(index + 1);
      expect(
        find.descendant(of: tile, matching: find.text('${index + 1}')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tile, matching: find.text(fragment.text)),
        findsOneWidget,
      );
    }
    expect(lineTile(longSong.fragments.length + 1), findsNothing);
  });

  testWidgets('CA-09 a click puts only that fragment live and highlighted', (
    tester,
  ) async {
    await pumpPanel(tester);
    expect(_highlightedLines(tester, 12), isEmpty);

    await tapOn(tester, lineTile(2));
    expect(liveText(tester), 'Doce, texto 2');
    expect(_highlightedLines(tester, 12), [2]);

    await tapOn(tester, lineTile(7));
    expect(liveText(tester), 'Doce, texto 7');
    expect(_highlightedLines(tester, 12), [7]);
  });

  testWidgets('CA-10 opening another content keeps what is live', (
    tester,
  ) async {
    await pumpPanel(tester);
    await tapOn(tester, lineTile(2));
    final before = shownState(tester);

    await openContent(tester, shortSong);

    expect(lineTile(4), findsNothing);
    expect(shownState(tester), before);
    expect(_highlightedLines(tester, 3), isEmpty);
    expect(find.text('En vivo: Doce'), findsOneWidget);

    await openContent(tester, longSong);
    expect(_highlightedLines(tester, 12), [2]);
  });

  group('Modes', () {
    Future<void> pressT(WidgetTester tester) =>
        press(tester, LogicalKeyboardKey.keyT, character: 't');
    Future<void> clickHideText(WidgetTester tester) =>
        tapOn(tester, find.text('Solo fondo'));
    Future<void> clickBlack(WidgetTester tester) =>
        tapOn(tester, find.text('Pantalla negra'));

    final controls =
        <String, (Future<void> Function(WidgetTester), ProjectionMode)>{
          'T': (pressT, ProjectionMode.textHidden),
          'the Solo fondo button': (clickHideText, ProjectionMode.textHidden),
          'the Pantalla negra button': (clickBlack, ProjectionMode.black),
        };

    for (final MapEntry(key: name, value: (use, mode)) in controls.entries) {
      testWidgets('CA-17 $name turns $mode on and off', (tester) async {
        await pumpPanel(tester);
        await tapOn(tester, lineTile(2));

        await use(tester);
        expect(shownState(tester).mode, mode);

        await use(tester);
        expect(shownState(tester).mode, ProjectionMode.normal);
        expect(liveText(tester), 'Doce, texto 2');
      });
    }

    testWidgets('CA-17 the other control switches directly to its mode', (
      tester,
    ) async {
      await pumpPanel(tester);

      await clickBlack(tester);
      await pressT(tester);
      expect(shownState(tester).mode, ProjectionMode.textHidden);

      await clickBlack(tester);
      expect(shownState(tester).mode, ProjectionMode.black);

      await clickHideText(tester);
      expect(shownState(tester).mode, ProjectionMode.textHidden);
    });
  });

  testWidgets('the Anterior and Siguiente buttons move the live fragment', (
    tester,
  ) async {
    await pumpPanel(tester);
    await tapOn(tester, lineTile(2));

    await tapOn(tester, find.byTooltip('Siguiente'));
    expect(liveText(tester), 'Doce, texto 3');

    await tapOn(tester, find.byTooltip('Anterior'));
    expect(liveText(tester), 'Doce, texto 2');
  });
}
