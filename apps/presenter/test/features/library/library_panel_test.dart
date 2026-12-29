import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/operator_panel.dart';

Future<void> _pumpSamples(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1400, 1400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        displayGatewayProvider.overrideWithValue(FakeDisplayGateway()),
      ],
      child: const PresenterApp(),
    ),
  );
  await tester.pump();
}

Future<void> _openSection(WidgetTester tester, String name) =>
    tapOn(tester, find.byKey(ValueKey('section-$name')));

Finder _item(String id) => find.byKey(ValueKey('open-$id'));

void main() {
  testWidgets('each section lists its own contents', (tester) async {
    await _pumpSamples(tester);
    expect(_item('song-1'), findsOneWidget);
    expect(_item('announcement-1'), findsNothing);

    await _openSection(tester, 'announcements');
    expect(_item('song-1'), findsNothing);
    expect(_item('announcement-1'), findsOneWidget);
  });

  testWidgets('search finds words inside the lyrics without accents', (
    tester,
  ) async {
    await _pumpSamples(tester);

    await tester.enterText(find.byType(TextField), 'CORAZON');
    await tester.pump();

    expect(_item('song-2'), findsOneWidget);
    expect(_item('song-1'), findsNothing);
  });

  testWidgets('Esc clears the search and restores the keyboard', (
    tester,
  ) async {
    await _pumpSamples(tester);
    await tapOn(tester, lineTile(2));
    await tester.enterText(find.byType(TextField), 'corazon');
    await tester.pump();
    expect(_item('song-1'), findsNothing);

    await press(tester, LogicalKeyboardKey.escape);
    expect(_item('song-1'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), startsWith('Primera frase de la línea 3'));
  });

  testWidgets('opening an announcement projects nothing', (tester) async {
    await _pumpSamples(tester);
    await _openSection(tester, 'announcements');

    await tapOn(tester, _item('announcement-2'));

    expect(lineTile(2), findsOneWidget);
    expect(shownState(tester), const ProjectionState());
  });

  testWidgets('an announcement can be projected from the list', (tester) async {
    await _pumpSamples(tester);
    await _openSection(tester, 'announcements');

    await tapOn(tester, find.byTooltip('Proyectar').last);
    expect(liveText(tester), 'Unidos en oración');

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), 'Comparte tu petición con nuestro equipo');
  });

  testWidgets('clicking a line leaves the search and restores the keyboard', (
    tester,
  ) async {
    await _pumpSamples(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(tester, LogicalKeyboardKey.keyK, character: 'k');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), isNull);

    await tapOn(tester, lineTile(2));
    await press(tester, LogicalKeyboardKey.arrowDown);

    expect(liveText(tester), startsWith('Primera frase de la línea 3'));
  });

  testWidgets('choosing a background changes only the background', (
    tester,
  ) async {
    await _pumpSamples(tester);
    await tapOn(tester, lineTile(2));
    final before = shownState(tester);

    await tester.ensureVisible(find.byTooltip('Atardecer'));
    await tapOn(tester, find.byTooltip('Atardecer'));

    expect(find.text('Atardecer'), findsOneWidget);
    expect(shownState(tester), before);
  });
}
