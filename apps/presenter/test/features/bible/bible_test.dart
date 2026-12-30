import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/widgets/chapter_text.dart';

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

  Future<void> tapVerse(
    WidgetTester tester,
    String text, {
    int button = kPrimaryButton,
  }) async {
    await tester.tapOnText(find.textRange.ofSubstring(text), buttons: button);
    await tester.pumpAndSettle();
  }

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

  testWidgets('one click projects the verse with its reference', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tapVerse(tester, 'Juan 3, texto 2-3.');

    final live = shownState(tester).liveFragment;
    expect(live?.text, 'Juan 3, texto 2-3.');
    expect(live?.citation, 'Juan 3:2-3 · ABC');
    expect(live?.attribution, '© Editorial');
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

  testWidgets('a right click marks the verse and adds it to the service', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');

    await tapVerse(tester, 'Juan 3, texto 4.', button: kSecondaryButton);
    expect(liveText(tester), isNull);
    await tapText(tester, 'Agregar Juan 3:4 · ABC al servicio');

    final saved = service.saved.single;
    expect(saved.section, ServiceSection.verses);
    expect(saved.content.origin.id, '7/JHN.3.4');
    expect(saved.content.fragments, isEmpty);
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

    await tapText(tester, 'Juan 3:4 · ABC');

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(find.text('Agregar Juan 3:4 · ABC al servicio'), findsOneWidget);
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
    await tapText(tester, 'Libros y capítulos');
    expect(find.text('NUEVO TESTAMENTO'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('book-JHN')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chapter-21')));
    await tester.pumpAndSettle();

    expect(chapterTitle('Juan 21'), findsOneWidget);
  });

  testWidgets('a version opens the same chapter and is remembered', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');
    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(find.text('© Editorial'), findsNothing);
    expect(bible.settings.versionId, '8');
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
    expect(find.text('Agregar Juan 3:1 · ABC al servicio'), findsOneWidget);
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

  testWidgets('changing the version never changes what is live', (
    tester,
  ) async {
    await openBible(tester);
    await search(tester, 'jn 3');
    await tapVerse(tester, 'Juan 3, texto 1.');

    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();

    expect(chapterTitle('Juan 3'), findsOneWidget);
    expect(shownState(tester).liveFragment?.citation, 'Juan 3:1 · ABC');
    expect(find.text('Agregar Juan 3:1 · XYZ al servicio'), findsOneWidget);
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
