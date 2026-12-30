import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/bible/widgets/chapter_reader.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';
import 'package:presenter/features/bible/widgets/version_buttons.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

void main() {
  late FakeBible bible;
  late FakeServicePlanRepository service;

  setUp(() {
    bible = FakeBible(settings: FakeBible.ready);
    service = FakeServicePlanRepository();
  });

  Future<void> openBible(WidgetTester tester) async {
    await pumpLibraryApp(tester, bible: bible, service: service);
    await tester.tap(find.byKey(const ValueKey('section-bible')));
    await tester.pumpAndSettle();
  }

  Finder chapterTitle(String title) =>
      find.descendant(of: find.byType(ChapterText), matching: find.text(title));

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('bible-search')), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<void> tapVerse(WidgetTester tester, String text) async {
    await tester.tapOnText(find.textRange.ofSubstring(text));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  Future<void> addVerse(WidgetTester tester, String text) async {
    await tester.tapOnText(find.textRange.ofSubstring(text));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapOnText(find.textRange.ofSubstring(text));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  Future<void> useVersion(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(ValueKey('version-$id')));
    await tester.pumpAndSettle();
  }

  VerseSelection? selection(WidgetTester tester) =>
      tester.widget<ChapterText>(find.byType(ChapterText)).selection;

  testWidgets('a reference opens the chapter without projecting', (
    tester,
  ) async {
    await openBible(tester);

    await search(tester, 'jn 3 2');

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(find.text('Un título'), findsOneWidget);
    expect(find.text('© Editorial'), findsOneWidget);
    expect(liveText(tester), isNull);
  });

  testWidgets('CA-13 one click projects the verse with its reference', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tapVerse(tester, 'Juan 3, texto 2-3.');

    final live = shownState(tester).liveFragment;
    expect(live?.text, 'Juan 3, texto 2-3.');
    expect(live?.citation, 'Juan 3:2-3 · ABC');
    expect(live?.attribution, isNull);
    expect(
      find.descendant(
        of: find.byType(OutputView),
        matching: find.text('© Editorial'),
      ),
      findsNothing,
    );
  });

  testWidgets('numbers project by verse, even inside a joined verse', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await typeDigits(tester, '4');
    expect(liveText(tester), 'Juan 3, texto 4.');
    await typeDigits(tester, '3');
    expect(liveText(tester), 'Juan 3, texto 2-3.');
    await typeDigits(tester, '5');
    expect(liveText(tester), 'Juan 3, texto 2-3.');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), 'Juan 3, texto 4.');
  });

  testWidgets('CA-09 a double click adds the verse and projects nothing', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await addVerse(tester, 'Juan 3, texto 4.');

    expect(liveText(tester), isNull);
    final saved = service.saved.single;
    expect(saved.section, ServiceSection.verses);
    expect(saved.content.origin.id, '7/JHN.3.4');
    expect(saved.content.fragments, isEmpty);
    expect(find.text('En Mi servicio: Juan 3:4 · ABC'), findsOneWidget);
  });

  testWidgets('CA-09 extra clicks after a double click do nothing', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    for (var click = 0; click < 3; click++) {
      await tester.tapOnText(find.textRange.ofSubstring('Juan 3, texto 4.'));
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.pump(const Duration(seconds: 1));

    expect(liveText(tester), isNull);
    expect(service.saved, hasLength(1));
  });

  testWidgets('CA-10 a click waits a moment before projecting', (tester) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tester.tapOnText(find.textRange.ofSubstring('Juan 3, texto 1.'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(liveText(tester), isNull);

    await tester.pump(const Duration(milliseconds: 60));
    expect(liveText(tester), 'Juan 3, texto 1.');
  });

  testWidgets('CA-10 a quick click on another verse wins', (tester) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tester.tapOnText(find.textRange.ofSubstring('Juan 3, texto 1.'));
    await tester.pump(const Duration(milliseconds: 80));
    await tapVerse(tester, 'Juan 3, texto 4.');

    expect(liveText(tester), 'Juan 3, texto 4.');
    expect(service.saved, isEmpty);
  });

  testWidgets('CA-10 leaving the chapter discards the waiting click', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tester.tapOnText(find.textRange.ofSubstring('Juan 3, texto 1.'));
    await tester.tap(find.byTooltip('Capítulo siguiente'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(chapterTitle('Juan 4'), findsOneWidget);
    expect(liveText(tester), isNull);
  });

  testWidgets('CA-11 CA-12 verses in a row are one item that opens marked', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await addVerse(tester, 'Juan 3, texto 4.');
    await addVerse(tester, 'Juan 3, texto 1.');
    expect(service.saved, hasLength(2));
    await addVerse(tester, 'Juan 3, texto 2-3.');
    await addVerse(tester, 'Juan 3, texto 2-3.');

    expect(service.saved.single.content.title, 'Juan 3:1-4 · ABC');
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.sermon);
    await tapText(tester, 'Juan 3:1-4 · ABC');
    expect(selection(tester), (first: 1, last: 4));
    expect(liveText(tester), isNull);

    await tapVerse(tester, 'Juan 3, texto 2-3.');
    await goBack(tester);
    final item = find.byKey(const ValueKey('plan-verses-0'));
    expect(
      find.descendant(of: item, matching: find.text('En vivo')),
      findsOneWidget,
    );
  });

  testWidgets('a verse of the service opens before visiting the Bible', (
    tester,
  ) async {
    final verse = FakeBible.chapterOf(
      FakeBible.version,
      FakeBible.john,
      3,
    ).serviceReference(4);
    service.plan = const ServicePlan().add(verse!);
    await pumpLibraryApp(tester, bible: bible, service: service);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.sermon);

    await tapText(tester, 'Juan 3:4 · ABC');

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(selection(tester), (first: 4, last: 4));
    expect(liveText(tester), isNull);
  });

  testWidgets(
    'when a chapter fails the live verse stays and the app explains',
    (tester) async {
      await openBible(tester);
      await search(tester, 'jn 3');
      await tapVerse(tester, 'Juan 3, texto 1.');
      bible.failure = BibleFailure.unavailable;

      await tester.tap(find.byTooltip('Capítulo siguiente'));
      await tester.pumpAndSettle();

      expect(find.textContaining('No se pudo leer la Biblia'), findsOneWidget);
      expect(chapterTitle('Juan 3'), findsOneWidget);
      expect(liveText(tester), 'Juan 3, texto 1.');
    },
  );

  testWidgets('the arrows cross from one book to the next', (tester) async {
    await openBible(tester);
    await search(tester, 'marcos 16');

    await tester.tap(find.byTooltip('Capítulo siguiente'));
    await tester.pumpAndSettle();
    expect(chapterTitle('Juan 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Capítulo anterior'));
    await tester.pumpAndSettle();
    expect(chapterTitle('Marcos 16'), findsOneWidget);
  });

  testWidgets('the picker opens a book and a chapter', (tester) async {
    await openBible(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Génesis 1'));
    await tester.pumpAndSettle();
    expect(find.text('NUEVO TESTAMENTO'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('book-JHN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chapter-21')));
    await tester.pumpAndSettle();

    expect(chapterTitle('Juan 21'), findsOneWidget);
  });

  testWidgets('a version opens the same chapter', (tester) async {
    await openBible(tester);
    await search(tester, 'jn 3');
    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(find.text('© Editorial'), findsNothing);
  });

  testWidgets('the first version is ready the first time', (tester) async {
    bible = FakeBible();
    await openBible(tester);

    await search(tester, 'jn 3');

    expect(chapterTitle('Juan 3'), findsOneWidget);
  });

  testWidgets('finds verses by words and opens the first one', (tester) async {
    await openBible(tester);

    await search(tester, 'TEXTÓ');

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(selection(tester), (first: 1, last: 1));
    expect(liveText(tester), isNull);

    await tapText(tester, 'Resultados');
    expect(find.text('6 VERSÍCULOS'), findsOneWidget);
  });

  testWidgets('a result opens or projects its verse', (tester) async {
    await openBible(tester);
    await tester.enterText(find.byKey(const ValueKey('bible-search')), 'texto');
    await tester.pumpAndSettle();

    await tapText(tester, 'Juan 4:2-3');
    expect(chapterTitle('Juan 4'), findsOneWidget);
    expect(liveText(tester), isNull);

    await tapText(tester, 'Resultados');
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('match-Juan 3:4')),
        matching: find.byTooltip('Proyectar este versículo'),
      ),
    );
    await tester.pumpAndSettle();
    expect(liveText(tester), 'Juan 3, texto 4.');
  });

  testWidgets('a result that fails to open is never projected', (tester) async {
    await openBible(tester);
    await tester.enterText(find.byKey(const ValueKey('bible-search')), 'texto');
    await tester.pumpAndSettle();
    bible.failure = BibleFailure.unavailable;

    await tester.tap(find.byTooltip('Proyectar este versículo').first);
    await tester.pumpAndSettle();

    expect(liveText(tester), isNull);
  });

  testWidgets('typing a reference does not list words', (tester) async {
    await openBible(tester);

    await tester.enterText(
      find.byKey(const ValueKey('bible-search')),
      'juan 3',
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Proyectar este versículo'), findsNothing);
  });

  group('What the Bible shows first', () {
    testWidgets('CA-01 Genesis 1, projecting nothing', (tester) async {
      await openBible(tester);

      expect(chapterTitle('Génesis 1'), findsOneWidget);
      expect(find.text('© Editorial'), findsOneWidget);
      expect(selection(tester), isNull);
      expect(liveText(tester), isNull);
    });

    testWidgets('CA-01 the RVR1960 goes first when it is there', (
      tester,
    ) async {
      const preferred = BibleVersion(
        id: 'RVR1960',
        abbreviation: 'RVR1960',
        title: 'Reina-Valera 1960',
        copyright: '© 1960',
      );
      bible = FakeBible(available: const [FakeBible.version, preferred]);
      await openBible(tester);

      expect(chapterTitle('Génesis 1'), findsOneWidget);
      expect(find.text('© 1960'), findsOneWidget);
    });

    testWidgets('CA-03 another version when the first is damaged', (
      tester,
    ) async {
      bible.damaged.add(FakeBible.version.id);
      await openBible(tester);

      expect(chapterTitle('Génesis 1'), findsOneWidget);
      await addVerse(tester, 'Génesis 1, texto 1.');
      expect(service.saved.single.content.title, 'Génesis 1:1 · XYZ');
    });
  });

  for (final width in [1400.0, 800.0]) {
    testWidgets('CA-04 the versions never cover the text at $width', (
      tester,
    ) async {
      await openBible(tester);
      tester.view.physicalSize = Size(width, 700);
      await tester.pumpAndSettle();

      final versions = tester.getRect(find.byType(VersionButtons));
      final reading = tester.getRect(
        find.descendant(
          of: find.byType(ChapterReader),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(versions.overlaps(reading), isFalse);
      for (final arrow in ['Capítulo anterior', 'Capítulo siguiente']) {
        expect(
          tester
              .getRect(find.byTooltip(arrow))
              .overlaps(tester.getRect(find.byType(ChapterText))),
          isFalse,
        );
      }
    });
  }

  group('Changing the version with something live', () {
    Future<void> projectJohn(WidgetTester tester, String text) async {
      await openBible(tester);
      await search(tester, 'jn 3');
      await tapVerse(tester, text);
    }

    testWidgets('CA-05 the live verse follows the version', (tester) async {
      await projectJohn(tester, 'Juan 3, texto 1.');
      final shown = <String?>[];
      ProviderScope.containerOf(tester.element(find.byType(ChapterReader)))
          .listen(
            projectionProvider,
            (_, state) => shown.add(state.liveFragment?.citation),
          );

      await useVersion(tester, '8');

      expect(shownState(tester).liveFragment?.citation, 'Juan 3:1 · XYZ');
      expect(shown, ['Juan 3:1 · XYZ']);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(shownState(tester).liveFragment?.citation, 'Juan 3:2-3 · XYZ');
    });

    testWidgets('CA-05 also from Mi servicio', (tester) async {
      await openBible(tester);
      await search(tester, 'jn 3');
      await addVerse(tester, 'Juan 3, texto 4.');
      await openSection(tester, 'service');
      await openServiceStep(tester, ServiceStep.sermon);
      await tapText(tester, 'Juan 3:4 · ABC');
      await tapVerse(tester, 'Juan 3, texto 4.');

      await useVersion(tester, '8');

      expect(shownState(tester).liveFragment?.citation, 'Juan 3:4 · XYZ');
    });

    testWidgets('CA-05 a version that joins verses shows the whole group', (
      tester,
    ) async {
      bible.versionsWithoutGroups.add('7');
      await projectJohn(tester, 'Juan 3, texto 3.');
      expect(shownState(tester).liveFragment?.citation, 'Juan 3:3 · ABC');

      await useVersion(tester, '8');

      expect(shownState(tester).liveFragment?.citation, 'Juan 3:2-3 · XYZ');
    });

    testWidgets('CA-06 the hidden text stays hidden', (tester) async {
      await projectJohn(tester, 'Juan 3, texto 1.');
      await tapText(tester, 'Solo fondo');

      await useVersion(tester, '8');

      expect(shownState(tester).mode, ProjectionMode.textHidden);
      expect(shownState(tester).liveFragment?.citation, 'Juan 3:1 · XYZ');
    });

    testWidgets('CA-07 a verse of another chapter stays', (tester) async {
      await projectJohn(tester, 'Juan 3, texto 1.');
      final before = shownState(tester);
      await search(tester, 'jn 4');

      await useVersion(tester, '8');

      expect(shownState(tester), before);
    });

    testWidgets('CA-07 a live song stays', (tester) async {
      await pumpLibraryApp(
        tester,
        bible: bible,
        songs: FakeSongRepository([shortSongEntity]),
      );
      await openContent(tester, shortSong);
      await tapOn(tester, lineTile(2));
      final before = shownState(tester);

      await openSection(tester, 'bible');
      await useVersion(tester, '8');

      expect(shownState(tester), before);
    });

    testWidgets('CA-08 a verse the version lacks stays and is explained', (
      tester,
    ) async {
      bible.omittedVerses['8'] = {4};
      await projectJohn(tester, 'Juan 3, texto 4.');
      final before = shownState(tester);

      await useVersion(tester, '8');

      expect(shownState(tester), before);
      expect(
        find.textContaining('Ese versículo no está en XYZ'),
        findsOneWidget,
      );
    });

    testWidgets('CA-08 a damaged version stays out and is explained', (
      tester,
    ) async {
      bible.damaged.add('8');
      await projectJohn(tester, 'Juan 3, texto 1.');
      final before = shownState(tester);

      await useVersion(tester, '8');

      expect(shownState(tester), before);
      expect(find.textContaining('No se pudo leer la Biblia'), findsOneWidget);
      await tapText(tester, 'Reintentar');
      expect(chapterTitle('Juan 3'), findsOneWidget);
      expect(find.textContaining('No se pudo leer la Biblia'), findsNothing);
    });
  });

  testWidgets('changing the version keeps the reading position', (
    tester,
  ) async {
    await openBible(tester);
    tester.view.physicalSize = const Size(1400, 450);
    await search(tester, 'jn 3');
    final reading = find.ancestor(
      of: find.byType(ChapterText),
      matching: find.byType(SingleChildScrollView),
    );
    await tester.drag(reading, const Offset(0, -2000));
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: reading, matching: find.byType(Scrollable)).first,
        )
        .position;
    final before = position.pixels;
    expect(before, greaterThan(0));

    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(position.pixels, closeTo(before, 60));
  });

  testWidgets('the chapter arrows leave with the Bible', (tester) async {
    await pumpLibraryApp(
      tester,
      bible: bible,
      songs: FakeSongRepository([shortSongEntity]),
    );
    await tester.tap(find.byKey(const ValueKey('section-bible')));
    await tester.pumpAndSettle();
    await search(tester, 'jn 3');
    expect(find.byTooltip('Capítulo siguiente'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('section-songs')));
    await tester.pumpAndSettle();
    await openContent(tester, shortSong);

    expect(find.byTooltip('Capítulo siguiente'), findsNothing);
  });

  testWidgets('results hide the chapter from the number keys', (tester) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tester.enterText(find.byKey(const ValueKey('bible-search')), 'texto');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await typeDigits(tester, '4');
    expect(liveText(tester), isNull);

    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();
    expect(find.text('6 VERSÍCULOS'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('bible-search')), '');
    await tester.pumpAndSettle();
    expect(chapterTitle('Juan 3'), findsOneWidget);
  });

  testWidgets('the service forgets a verse when the Bible moves on', (
    tester,
  ) async {
    final verse = FakeBible.chapterOf(
      FakeBible.version,
      FakeBible.john,
      3,
    ).serviceReference(4);
    service.plan = const ServicePlan().add(verse!);
    await pumpLibraryApp(tester, bible: bible, service: service);
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.sermon);
    await tapText(tester, 'Juan 3:4 · ABC');

    await openSection(tester, 'bible');
    expect(chapterTitle('Juan 3'), findsOneWidget);
    await search(tester, 'marcos 2');
    await openSection(tester, 'service');

    expect(find.byKey(const ValueKey('plan-verses-0')), findsOneWidget);
  });

  testWidgets('explains an unknown reference', (tester) async {
    await openBible(tester);

    await search(tester, 'nada 3');

    expect(
      find.text('No encuentro esa cita ni esas palabras.'),
      findsOneWidget,
    );
  });
}
