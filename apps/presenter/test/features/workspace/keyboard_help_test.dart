import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';

const _sections = ['songs', 'bible', 'announcements', 'service'];

void main() {
  final help = find.byKey(const ValueKey('keyboard-help'));
  final button = find.byTooltip('Teclas');

  Finder inHelp(Finder finder) => find.descendant(of: help, matching: finder);
  Finder group(String name) => inHelp(find.byKey(ValueKey('help-$name')));

  Future<void> openPanel(WidgetTester tester) => pumpLibraryApp(
    tester,
    songs: FakeSongRepository([longSongEntity, shortSongEntity]),
  );

  testWidgets('028 CA-12 the key and the button open the help', (tester) async {
    await openPanel(tester);
    expect(help, findsNothing);

    await tapKey(tester, LogicalKeyboardKey.f1);
    expect(help, findsOneWidget);
    await tapKey(tester, escapeKey);
    expect(help, findsNothing);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(help, findsOneWidget);
    await tapKey(tester, LogicalKeyboardKey.f1);
    expect(help, findsOneWidget);
  });

  testWidgets('028 CA-12 the keys of the current tab are first', (
    tester,
  ) async {
    await openPanel(tester);

    for (final current in _sections) {
      await openSection(tester, current);
      await tapKey(tester, LogicalKeyboardKey.f1);
      final top = tester.getTopLeft(group(current)).dy;
      for (final other in _sections.where((name) => name != current)) {
        expect(tester.getTopLeft(group(other)).dy, greaterThan(top));
      }
      await tapKey(tester, escapeKey);
    }
  });

  testWidgets('028 CA-12 on a Mac it shows the keys of a Mac', (tester) async {
    await openPanel(tester);
    await tapKey(tester, LogicalKeyboardKey.f1);

    for (final key in ['⌘ K', '⌘ N', '⌘ S', '⌥ Enter', '⌘ Enter', 'F1']) {
      expect(inHelp(find.text(key)), findsWidgets, reason: key);
    }
    expect(inHelp(find.textContaining('Ctrl')), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    '028 CA-12 elsewhere it shows Ctrl and Alt',
    (tester) async {
      await openPanel(tester);
      await tapKey(tester, LogicalKeyboardKey.f1);

      for (final key in ['Ctrl K', 'Ctrl S', 'Alt Enter']) {
        expect(inHelp(find.text(key)), findsWidgets, reason: key);
      }
      expect(inHelp(find.textContaining('⌘')), findsNothing);
      expect(inHelp(find.textContaining('⌥')), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('028 CA-12 the help fits a narrow window', (tester) async {
    await openPanel(tester);
    tester.view.physicalSize = const Size(800, 700);
    await tester.pumpAndSettle();

    expect(button.hitTestable(), findsOneWidget);
    await tapKey(tester, LogicalKeyboardKey.f1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('028 CA-13 with the help open the panel stays still', (
    tester,
  ) async {
    await openPanel(tester);
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    final live = shownState(tester);
    await tapKey(tester, LogicalKeyboardKey.f1);

    await tapKey(tester, down);
    await tapKey(tester, down, holding: command);
    await tapKey(tester, delete, holding: command);
    await tapKey(tester, LogicalKeyboardKey.keyN, holding: command);

    expect(help, findsOneWidget);
    expect(find.byKey(const ValueKey('editor-title')), findsNothing);
    expect(shownState(tester), live);
  });
}
