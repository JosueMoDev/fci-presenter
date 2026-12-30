import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/bible/widgets/book_list.dart';
import 'package:presenter/features/bible/widgets/chapter_grid.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const LogicalKeyboardKey _command = LogicalKeyboardKey.metaLeft;
const LogicalKeyboardKey _option = LogicalKeyboardKey.altLeft;
const LogicalKeyboardKey _down = LogicalKeyboardKey.arrowDown;
const LogicalKeyboardKey _up = LogicalKeyboardKey.arrowUp;
const LogicalKeyboardKey _right = LogicalKeyboardKey.arrowRight;
const LogicalKeyboardKey _left = LogicalKeyboardKey.arrowLeft;
const LogicalKeyboardKey _enter = LogicalKeyboardKey.enter;

void main() {
  final picker = find.byType(PickerDialog);
  final bibleSearch = find.byKey(const ValueKey('bible-search'));
  late FakeServicePlanRepository service;

  setUp(() => service = FakeServicePlanRepository());

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PresenterApp)));

  int? focused(WidgetTester tester) =>
      container(tester).read(verseFocusProvider);

  String? opened(WidgetTester tester) =>
      container(tester).read(bibleProvider).chapter?.title;

  BibleBook selectedBook(WidgetTester tester) =>
      tester.widget<ChapterGrid>(find.byType(ChapterGrid)).book;

  int? marked(WidgetTester tester) =>
      tester.widget<ChapterGrid>(find.byType(ChapterGrid)).markedNumber;

  Future<void> hold(
    WidgetTester tester,
    LogicalKeyboardKey modifier,
    LogicalKeyboardKey key,
  ) async {
    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String text) async {
    tester.testTextInput.enterText(text);
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<void> openPanel(WidgetTester tester) async {
    await pumpLibraryApp(
      tester,
      bible: FakeBible(settings: FakeBible.ready),
      songs: FakeSongRepository([longSongEntity]),
      service: service,
    );
    await openSection(tester, 'bible');
  }

  Future<void> openBooks(WidgetTester tester) =>
      hold(tester, _command, LogicalKeyboardKey.keyL);

  Future<void> openChapter(WidgetTester tester, String text) async {
    await openBooks(tester);
    await write(tester, text);
    await submit(tester);
  }

  testWidgets('CA-01 CA-05 the arrows go through the books', (tester) async {
    await openPanel(tester);
    await openBooks(tester);

    await tapKey(tester, _up);
    expect(selectedBook(tester).id, 'GEN');
    for (final id in ['MRK', 'JHN', 'JHN']) {
      await tapKey(tester, _down);
      expect(selectedBook(tester).id, id);
      expect(marked(tester), 1);
    }
    await tapKey(tester, _up);
    expect(selectedBook(tester).id, 'MRK');
  });

  testWidgets('CA-02 a search limits the books and keeps the text', (
    tester,
  ) async {
    await openPanel(tester);
    await openBooks(tester);
    await write(tester, 'juan');
    await tapKey(tester, _down);
    await tapKey(tester, _up);

    expect(selectedBook(tester).id, 'JHN');
    expect(find.text('juan'), findsOneWidget);
  });

  testWidgets('CA-03 option goes through the chapters', (tester) async {
    await openPanel(tester);
    await openBooks(tester);
    await write(tester, 'juan');

    for (final (key, expected) in [
      (_left, 1),
      (_up, 1),
      (_right, 2),
      (_down, 8),
      (_down, 14),
      (_down, 20),
      (_down, 20),
      (_right, 21),
      (_right, 21),
      (_up, 15),
      (_left, 14),
    ]) {
      await hold(tester, _option, key);
      expect(marked(tester), expected);
    }
    expect(selectedBook(tester).id, 'JHN');
  });

  testWidgets('CA-04 the marked chapter is always visible', (tester) async {
    const psalms = BibleBook(
      id: 'PSA',
      name: 'Salmos',
      testament: Testament.old,
      chapterCount: 150,
    );
    for (final number in [1, 60, 61, 150, 100, 7]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 480,
              height: 500,
              child: ChapterGrid(
                book: psalms,
                shownNumber: null,
                markedNumber: number,
                onOpen: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final grid = tester.getRect(find.byType(ChapterGrid));
      final mark = tester.getRect(find.byKey(const ValueKey('marked-chapter')));
      expect(mark.top, greaterThanOrEqualTo(grid.top), reason: '$number');
      expect(mark.bottom, lessThanOrEqualTo(grid.bottom), reason: '$number');
    }
  });

  testWidgets('CA-04 the selected book is always visible', (tester) async {
    final books = [
      for (var number = 0; number < 66; number++)
        BibleBook(
          id: '$number',
          name: 'Libro $number',
          testament: number < 39 ? Testament.old : Testament.newer,
          chapterCount: 5,
        ),
    ];
    for (final number in [0, 12, 13, 39, 65, 64, 38, 0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: SizedBox(
              width: 280,
              height: 500,
              child: BookList(
                books: books,
                selected: books[number],
                isFiltered: false,
                onSelect: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final list = tester.getRect(find.byType(BookList));
      final book = tester.getRect(find.byKey(ValueKey('book-$number')));
      expect(book.top, greaterThanOrEqualTo(list.top), reason: '$number');
      expect(book.bottom, lessThanOrEqualTo(list.bottom), reason: '$number');
    }
  });

  testWidgets('CA-05 the chapter being read is marked', (tester) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 7');
    await openBooks(tester);
    expect(marked(tester), 7);

    await tapKey(tester, _up);
    expect(marked(tester), 1);
    await tapKey(tester, _down);
    expect(marked(tester), 7);
  });

  testWidgets('CA-06 enter opens the marked chapter', (tester) async {
    await openPanel(tester);
    await openBooks(tester);
    await write(tester, 'juan 3');
    expect(marked(tester), 3);
    await hold(tester, _option, _right);
    await submit(tester);

    expect(picker, findsNothing);
    expect(opened(tester), 'Juan 4');
  });

  testWidgets('CA-06 enter also works after clicking a book', (tester) async {
    await openPanel(tester);
    await openBooks(tester);
    await tester.tap(find.byKey(const ValueKey('book-MRK')));
    await tester.pumpAndSettle();
    await hold(tester, _option, _down);
    await tester.sendKeyDownEvent(_enter);
    await tester.pumpAndSettle();
    await tester.sendKeyRepeatEvent(_enter);
    await tester.sendKeyUpEvent(_enter);
    await tester.pumpAndSettle();

    expect(opened(tester), 'Marcos 7');
    expect(liveText(tester), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('CA-07 a written verse gets the focus', (tester) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3 3');

    expect(focused(tester), 2);
    await tapKey(tester, _enter);
    expect(liveText(tester), 'Juan 3, texto 2-3.');
  });

  testWidgets('CA-08 the window never changes what is live', (tester) async {
    await openPanel(tester);
    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    final live = shownState(tester);

    await openBooks(tester);
    await tapKey(tester, _down);
    await hold(tester, _option, _right);
    await submit(tester);

    expect(opened(tester), 'Marcos 2');
    expect(shownState(tester), live);
  });

  testWidgets('CA-09 CA-10 the first verse is ready and enter projects it', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    expect(focused(tester), 1);
    expect(liveText(tester), isNull);

    await tapKey(tester, _enter);
    expect(liveText(tester), 'Juan 3, texto 1.');
    expect(focused(tester), isNull);
    await tapKey(tester, _down);
    expect(liveText(tester), 'Juan 3, texto 2-3.');

    await openChapter(tester, 'juan 3');
    expect(focused(tester), isNull);
    await openChapter(tester, 'juan 3 4');
    expect(focused(tester), 4);
    expect(liveText(tester), 'Juan 3, texto 2-3.');
  });

  testWidgets('CA-09 the main search and the chapter arrows also focus', (
    tester,
  ) async {
    await openPanel(tester);
    await tester.enterText(bibleSearch, 'juan 3');
    await submit(tester);
    expect(focused(tester), 1);

    await hold(tester, _command, _down);
    await tester.tap(find.byTooltip('Capítulo siguiente'));
    await tester.pumpAndSettle();
    expect(opened(tester), 'Juan 4');
    expect(focused(tester), 1);
    await tapKey(tester, _enter);
    expect(liveText(tester), 'Juan 4, texto 1.');
  });

  testWidgets('CA-09 enter leaves the search it came from', (tester) async {
    await openPanel(tester);
    await tester.tap(bibleSearch);
    await tester.pumpAndSettle();
    await openChapter(tester, 'marcos 2');
    await tapKey(tester, _enter);

    expect(liveText(tester), 'Marcos 2, texto 1.');
  });

  testWidgets('CA-11 enter projects nothing when the app starts', (
    tester,
  ) async {
    await openPanel(tester);
    await tapKey(tester, _enter);

    expect(focused(tester), isNull);
    expect(liveText(tester), isNull);
  });

  testWidgets('CA-12 command and the arrows move the focus', (tester) async {
    await openPanel(tester);
    for (final expected in [1, 2, 4, 4]) {
      await hold(tester, _command, _down);
      expect(focused(tester), expected);
    }
    for (final expected in [2, 1, 1]) {
      await hold(tester, _command, _up);
      expect(focused(tester), expected);
    }
    expect(liveText(tester), isNull);

    await tapKey(tester, _enter);
    await hold(tester, _command, _down);
    expect(focused(tester), 2);
    expect(liveText(tester), 'Génesis 1, texto 1.');
  });

  testWidgets('CA-12 the focused verse is always visible', (tester) async {
    final chapter = BibleChapter(
      version: FakeBible.version,
      book: FakeBible.john,
      number: 1,
      blocks: [
        ChapterBlock(
          verses: [
            for (var verse = 1; verse <= 80; verse++)
              VerseText(
                verse: verse,
                label: '$verse',
                text: 'Verso $verse, un texto que ocupa algo de espacio.',
              ),
          ],
        ),
      ],
    );
    for (final verse in [1, 40, 80, 79, 20, 1]) {
      await tester.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(
            child: ChapterText(
              chapter: chapter,
              opening: 1,
              selection: null,
              liveFragmentId: null,
              focusedVerse: verse,
              onProject: (_) {},
              onAdd: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final part = find.textRange.ofSubstring('Verso $verse,');
      final area = tester.getRect(find.byType(SingleChildScrollView));
      final boxes = part.evaluate().single.renderObject.getBoxesForSelection(
        TextSelection(
          baseOffset: part.evaluate().single.textRange.start,
          extentOffset: part.evaluate().single.textRange.end,
        ),
      );
      final origin = part.evaluate().single.renderObject.localToGlobal(
        Offset.zero,
      );
      final top = origin.dy + boxes.first.top;
      final bottom = origin.dy + boxes.last.bottom;
      expect(top, greaterThanOrEqualTo(area.top), reason: '$verse');
      expect(bottom, lessThanOrEqualTo(area.bottom), reason: '$verse');
    }
  });

  TextStyle? styleOf(WidgetTester tester, String text) {
    TextStyle? found;
    for (final part in tester.widgetList<RichText>(
      find.descendant(
        of: find.byType(ChapterText),
        matching: find.byType(RichText),
      ),
    )) {
      part.text.visitChildren((span) {
        if (span is TextSpan && span.text == text) found = span.style;
        return true;
      });
    }
    return found;
  }

  testWidgets('CA-18 the mark looks like a click and follows what is live', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    final ready = styleOf(tester, 'Juan 3, texto 1.');
    expect(ready?.backgroundColor, isNotNull);
    expect(ready?.decoration, TextDecoration.underline);

    await tapKey(tester, _enter);
    expect(styleOf(tester, 'Juan 3, texto 1.'), ready);

    await tapKey(tester, _down);
    expect(styleOf(tester, 'Juan 3, texto 2-3.'), ready);
    final left = styleOf(tester, 'Juan 3, texto 1.');
    expect(left?.backgroundColor, isNull);
    expect(left?.decoration, isNull);

    await hold(tester, _command, _down);
    final next = styleOf(tester, 'Juan 3, texto 4.');
    expect(styleOf(tester, 'Juan 3, texto 2-3.'), ready);
    expect(next?.backgroundColor, isNull);
    expect(next?.color, isNotNull);
  });

  testWidgets('CA-20 the arrows start from the opened chapter', (tester) async {
    await openPanel(tester);
    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    await openChapter(tester, 'juan 3');
    expect(liveText(tester), 'Doce, texto 3');

    await tapKey(tester, _down);
    expect(liveText(tester), 'Juan 3, texto 2-3.');
    await tapKey(tester, _down);
    expect(liveText(tester), 'Juan 3, texto 4.');
  });

  testWidgets('CA-20 without the mark or the chapter they move what is live', (
    tester,
  ) async {
    await openPanel(tester);
    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    await openChapter(tester, 'juan 3');
    await openSection(tester, 'songs');
    await tapKey(tester, _down);
    expect(liveText(tester), 'Doce, texto 4');

    await openSection(tester, 'bible');
    await tapKey(tester, LogicalKeyboardKey.escape);
    await tapKey(tester, _down);
    expect(liveText(tester), 'Doce, texto 5');
  });

  testWidgets('CA-13 command and enter add the verse without projecting', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    await hold(tester, _command, _down);
    await hold(tester, _command, _enter);

    expect(service.saved.single.content.origin.id, '7/JHN.3.2-3');
    expect(find.text('En Mi servicio: Juan 3:2-3 · ABC'), findsOneWidget);
    expect(liveText(tester), isNull);
    expect(focused(tester), 2);
  });

  testWidgets('CA-14 escape, a number and a click remove the focus', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    await tapKey(tester, LogicalKeyboardKey.escape);
    expect(focused(tester), isNull);
    expect(liveText(tester), isNull);

    await hold(tester, _command, _down);
    await typeDigits(tester, '4');
    expect(focused(tester), isNull);

    await hold(tester, _command, _up);
    expect(focused(tester), 2);
    await tester.tapOnText(find.textRange.ofSubstring('Juan 3, texto 1.'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(focused(tester), isNull);
  });

  testWidgets('CA-14 the plain arrows leave the focus where it was', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    await tapKey(tester, _enter);
    await openChapter(tester, 'juan 3 4');
    await tapKey(tester, _down);

    expect(liveText(tester), 'Juan 3, texto 2-3.');
    expect(focused(tester), 4);
  });

  testWidgets('CA-15 a half written number goes before the focus', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3 4');
    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await typeDigits(tester, '1');
    await tapKey(tester, LogicalKeyboardKey.escape);
    expect(focused(tester), 4);
    await typeDigits(tester, '1');
    await tapKey(tester, _enter);

    expect(liveText(tester), 'Doce, texto 1');
    expect(focused(tester), 4);
  });

  testWidgets('CA-16 a hidden chapter or an open field ignore the focus', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');

    await openSection(tester, 'songs');
    await tapKey(tester, _enter);
    await hold(tester, _command, _down);
    expect(liveText(tester), isNull);
    expect(focused(tester), 1);

    await openSection(tester, 'bible');
    await openBooks(tester);
    await hold(tester, _command, _down);
    expect(focused(tester), 1);
    await tapKey(tester, LogicalKeyboardKey.escape);

    await tester.enterText(bibleSearch, 'juan');
    await tester.pumpAndSettle();
    await hold(tester, _command, _down);
    await hold(tester, _command, _enter);
    expect(focused(tester), 1);
    expect(service.saved, isEmpty);
  });

  testWidgets('CA-16 an empty search gives the arrows back', (tester) async {
    await openPanel(tester);
    await tester.tap(bibleSearch);
    await tester.pumpAndSettle();
    await hold(tester, _command, _down);
    await tapKey(tester, _enter);

    expect(liveText(tester), 'Génesis 1, texto 1.');
  });

  testWidgets('CA-17 the focus survives a version change', (tester) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3 4');
    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();

    expect(focused(tester), 4);
    await tapKey(tester, _enter);
    expect(shownState(tester).liveFragment?.citation, 'Juan 3:4 · XYZ');
  });

  testWidgets('CA-17 it works in a chapter opened from the service', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3 4');
    await hold(tester, _command, _enter);
    await openChapter(tester, 'marcos 1');
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.sermon);
    await tapText(tester, 'Juan 3:4 · ABC');

    expect(focused(tester), 4);
    await hold(tester, _command, _up);
    await tapKey(tester, _enter);
    expect(liveText(tester), 'Juan 3, texto 2-3.');
  });
}
