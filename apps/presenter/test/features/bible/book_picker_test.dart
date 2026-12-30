import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/projection/projection_screen.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

void main() {
  final picker = find.byType(PickerDialog);
  final field = find.byKey(const ValueKey('book-search'));

  Finder book(String id) => find.byKey(ValueKey('book-$id'));
  Finder chapter(int number) => find.byKey(ValueKey('chapter-$number'));

  Future<void> openPicker(WidgetTester tester) async {
    await pumpLibraryApp(tester, songs: FakeSongRepository([shortSongEntity]));
    await openContent(tester, shortSong);
    await tapOn(tester, lineTile(1));
    await openSection(tester, 'bible');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Génesis 1'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    tester.testTextInput.enterText(text);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  BibleChapter? openChapter(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ProjectionScreen)))
          .read(bibleProvider)
          .chapter;

  testWidgets('CA-01 CA-03 typing filters and chooses the first book', (
    tester,
  ) async {
    await openPicker(tester);

    await type(tester, 'ju');

    expect(book('JHN'), findsOneWidget);
    expect(book('GEN'), findsNothing);
    expect(chapter(21), findsOneWidget);
    expect(chapter(22), findsNothing);
  });

  testWidgets('CA-04 enter opens the written chapter', (tester) async {
    await openPicker(tester);
    await type(tester, 'juan 3');
    await enter(tester);

    expect(picker, findsNothing);
    expect(openChapter(tester)?.title, 'Juan 3');
  });

  testWidgets('CA-04 without a number enter opens the first chapter', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'marcos');
    await enter(tester);

    expect(openChapter(tester)?.title, 'Marcos 1');
  });

  testWidgets('CA-05 what does not exist is explained and changes nothing', (
    tester,
  ) async {
    await openPicker(tester);
    final before = openChapter(tester);

    await type(tester, 'xyz');
    expect(find.text('No encuentro ese libro.'), findsOneWidget);
    await enter(tester);
    expect(picker, findsOneWidget);

    await type(tester, 'juan 99');
    await enter(tester);
    expect(find.text('Juan tiene 21 capítulos.'), findsOneWidget);
    expect(picker, findsOneWidget);
    expect(openChapter(tester), before);
  });

  testWidgets('CA-06 clearing brings every book back', (tester) async {
    await openPicker(tester);
    await type(tester, 'juan');
    await type(tester, '');

    for (final id in ['GEN', 'MRK', 'JHN']) {
      expect(book(id), findsOneWidget);
    }
    expect(chapter(50), findsOneWidget);
  });

  testWidgets('CA-07 typing and closing never change what is live', (
    tester,
  ) async {
    await openPicker(tester);
    final live = shownState(tester);

    for (final key in [
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.keyT,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await press(tester, key);
    }
    await type(tester, 'juan 2');
    expect(shownState(tester), live);

    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(picker, findsNothing);
    expect(shownState(tester), live);
  });

  testWidgets('CA-08 the last chapter ends with its margin', (tester) async {
    await openPicker(tester);
    await tester.drag(find.byType(GridView), const Offset(0, -2000));
    await tester.pumpAndSettle();

    final window = tester.getRect(
      find.descendant(of: picker, matching: find.byType(Material)).first,
    );
    final last = tester.getRect(chapter(50));
    expect(window.bottom - last.bottom, greaterThanOrEqualTo(24));
    expect(tester.getRect(chapter(6)).right, lessThan(window.right - 23));
    expect(tester.getRect(field).left - window.left, 24);
    expect(tester.getRect(field).top - window.top, 24);
  });

  testWidgets('CA-09 a clicked book keeps its chapters after a search', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'juan');
    await type(tester, '');
    await tester.tap(book('MRK'));
    await tester.pumpAndSettle();
    await tester.tap(chapter(16));
    await tester.pumpAndSettle();

    expect(openChapter(tester)?.title, 'Marcos 16');
  });

  Future<void> pressCommand(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(tester, key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
  }

  for (final section in ['songs', 'service', 'settings', 'bible']) {
    testWidgets('CA-10 the command opens the books from $section', (
      tester,
    ) async {
      await pumpLibraryApp(
        tester,
        songs: FakeSongRepository([shortSongEntity]),
      );
      await openContent(tester, shortSong);
      await tapOn(tester, lineTile(1));
      final live = shownState(tester);
      await openSection(tester, section);

      await pressCommand(tester, LogicalKeyboardKey.keyL);
      expect(picker, findsOneWidget);
      await pressCommand(tester, LogicalKeyboardKey.keyL);
      expect(picker, findsOneWidget);

      await type(tester, 'juan 3');
      await enter(tester);
      expect(picker, findsNothing);
      expect(openChapter(tester)?.title, 'Juan 3');
      expect(find.byKey(const ValueKey('bible-search')), findsOneWidget);
      expect(shownState(tester), live);
    });
  }

  testWidgets('CA-11 the search command stays inside the window', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'juan');
    await tester.tap(book('JHN'));
    await tester.pumpAndSettle();
    final input = tester.widget<TextField>(field);
    input.focusNode?.unfocus();
    await tester.pumpAndSettle();

    await pressCommand(tester, LogicalKeyboardKey.keyK);

    expect(input.focusNode?.hasFocus, isTrue);
    expect(
      input.controller?.selection,
      const TextSelection(baseOffset: 0, extentOffset: 4),
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('bible-search')))
          .focusNode
          ?.hasFocus,
      isFalse,
    );
  });
}
