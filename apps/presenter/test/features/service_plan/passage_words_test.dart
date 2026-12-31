import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_section.dart';

import '../../support/fake_bible.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/service_app.dart';

class _GatedBible extends FakeBible {
  new() : super(settings: FakeBible.ready);

  final gates = <String, Completer<void>>{};

  @override
  Future<Result<BibleMatches, BibleFailure>> search(
    BibleVersion version,
    String query,
  ) async {
    await gates[query]?.future;
    return await super.search(version, query);
  }
}

void main() {
  setUpAll(loadRealFonts);

  const unknown = 'No encuentro esa cita ni esas palabras.';
  final picker = find.byType(PickerDialog);
  final confirm = keyed('passage-confirm');
  final results = keyed('passage-results');
  final marked = keyed('marked-match');

  Finder match(String citation) => keyed('passage-match-$citation');

  Finder markedMatch(String citation) => inside(marked, match(citation));

  Future<ServiceApp> openPicker(
    WidgetTester tester, {
    ServiceStep step = ServiceStep.reading,
    ServicePlan plan = const ServicePlan(),
    FakeBible? bible,
    Size window = const Size(1440, 900),
  }) async {
    final app = ServiceApp(plan: plan, bible: bible);
    await app.open(tester, window: window);
    await openStep(tester, step);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> type(WidgetTester tester, String text) =>
      write(tester, 'book-search', text);

  Future<void> enter(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<void> pressCommand(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await press(tester, key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
  }

  List<String> titles(ServiceApp app, ServiceSection section) => [
    for (final item in app.service.plan.itemsIn(section)) item.content.title,
  ];

  testWidgets('040 CA-01 words show the verses of the Bible search', (
    tester,
  ) async {
    final app = await openPicker(tester);
    await type(tester, 'texto');

    final found = await app.bible.search(FakeBible.version, 'texto');
    final citations = switch (found) {
      Success(:final value) => [for (final m in value.shown) m.citation],
      Failure() => <String>[],
    };
    expect(citations, hasLength(6));
    final tops = [
      for (final citation in citations.take(4))
        tester.getTopLeft(match(citation)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('6 versículos'), findsOneWidget);
    expect(keyed('chapter-1'), findsNothing);
    for (final id in ['GEN', 'MRK', 'JHN']) {
      expect(keyed('book-$id'), findsOneWidget);
    }
  });

  testWidgets('040 the whole hint can be read', (tester) async {
    await openPicker(tester);

    final hint = tester.renderObject<RenderParagraph>(
      inside(picker, find.text('Juan 3 16 o palabras')),
    );
    expect(hint.didExceedMaxLines, isFalse);
    expect(
      hint.getMaxIntrinsicWidth(double.infinity),
      lessThan(hint.size.width + 1),
    );
  });

  testWidgets('040 CA-01 two letters do not search words', (tester) async {
    await openPicker(tester);
    await type(tester, 'te');

    expect(match('Juan 3:1'), findsNothing);
    expect(find.text(unknown), findsOneWidget);
  });

  testWidgets('040 CA-02 a citation opens as before', (tester) async {
    await openPicker(tester);
    await type(tester, 'jn 3 4');

    expect(match('Juan 3:1'), findsNothing);
    expect(keyed('chapter-3'), findsOneWidget);
    await enter(tester);
    expect(find.text('Juan 3:4'), findsOneWidget);
  });

  testWidgets('040 CA-02 a book without verses shows its chapters', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'marcos');

    expect(keyed('chapter-16'), findsOneWidget);
    await enter(tester);
    expect(find.text('Marcos 1'), findsOneWidget);
  });

  testWidgets('040 CA-02 a chapter that does not exist is explained', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'juan 99');
    await enter(tester);

    expect(find.text('Juan tiene 21 capítulos.'), findsOneWidget);
  });

  testWidgets('040 CA-03 a click opens the verse and it can grow', (
    tester,
  ) async {
    final app = await openPicker(tester);
    await type(tester, 'texto');
    await tapAndSettle(tester, match('Juan 3:2-3'));

    expect(find.text('Juan 3:2-3'), findsOneWidget);
    await tapAndSettle(tester, keyed('passage-verse-4'));
    expect(find.text('Juan 3:2-4'), findsOneWidget);
    await tapAndSettle(tester, confirm);

    expect(picker, findsNothing);
    expect(titles(app, ServiceSection.reading), ['Juan 3:2-4 · ABC']);
  });

  testWidgets('040 CA-03 enter opens the first result', (tester) async {
    final app = await openPicker(tester);
    await type(tester, 'texto');
    expect(markedMatch('Juan 3:1'), findsOneWidget);
    await enter(tester);
    await pressCommand(tester, LogicalKeyboardKey.enter);

    expect(titles(app, ServiceSection.reading), ['Juan 3:1 · ABC']);
  });

  testWidgets('040 CA-04 the results come back as they were', (tester) async {
    await openPicker(tester);
    await type(tester, 'texto');
    await tapAndSettle(tester, match('Juan 3:4'));
    expect(match('Juan 3:4'), findsNothing);
    await tapAndSettle(tester, results);

    expect(find.text('6 versículos'), findsOneWidget);
    expect(markedMatch('Juan 3:4'), findsOneWidget);
    expect(
      tester.widget<TextField>(keyed('book-search')).controller?.text,
      'texto',
    );
  });

  testWidgets('040 CA-04 a chosen book can go back to the results', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'texto');
    await tapAndSettle(tester, keyed('book-MRK'));
    expect(keyed('chapter-16'), findsOneWidget);
    await tapAndSettle(tester, results);

    expect(match('Juan 3:1'), findsOneWidget);
  });

  testWidgets('040 CA-05 a book that is also a word shows both', (
    tester,
  ) async {
    await openPicker(tester);
    await type(tester, 'juan');

    expect(keyed('book-JHN'), findsOneWidget);
    expect(keyed('book-GEN'), findsNothing);
    expect(match('Juan 3:1'), findsOneWidget);
    expect(marked, findsNothing);
    await enter(tester);
    expect(find.text('Juan 1'), findsOneWidget);
  });

  testWidgets('040 CA-05 a marked result wins over the book', (tester) async {
    await openPicker(tester);
    await type(tester, 'juan');
    await pressCommand(tester, LogicalKeyboardKey.arrowDown);
    expect(markedMatch('Juan 3:1'), findsOneWidget);
    await enter(tester);

    expect(find.text('Juan 3:1'), findsOneWidget);
  });

  testWidgets('040 CA-06 without results enter does nothing', (tester) async {
    final app = await openPicker(tester);
    await type(tester, 'nada parecido');
    expect(find.text(unknown), findsOneWidget);
    await enter(tester);

    expect(picker, findsOneWidget);
    expect(confirm, findsNothing);
    expect(app.service.plan.items, isEmpty);

    await type(tester, '');
    expect(find.text(unknown), findsNothing);
    expect(keyed('chapter-50'), findsOneWidget);
  });

  testWidgets('040 CA-07 CA-11 the version belongs to the window', (
    tester,
  ) async {
    final app = await openPicker(tester);
    final live = app.live;
    final bible = app.container.read(bibleProvider);
    await type(tester, 'texto');
    await pressCommand(tester, LogicalKeyboardKey.arrowDown);
    await tapAndSettle(tester, inside(picker, keyed('version-8')));
    expect(match('Juan 3:1'), findsOneWidget);
    await tapAndSettle(tester, match('Juan 4:1'));
    await tapAndSettle(tester, confirm);

    expect(titles(app, ServiceSection.reading), ['Juan 4:1 · XYZ']);
    expect(app.live, live);
    expect(app.container.read(bibleProvider), same(bible));
    expect(
      app.container.read(libraryQueryProvider(LibrarySection.bible)),
      isEmpty,
    );
  });

  testWidgets('040 CA-11 another version keeps the chosen verses', (
    tester,
  ) async {
    final bible = FakeBible(settings: FakeBible.ready)
      ..versionsWithoutGroups.add('8');
    final app = await openPicker(tester, bible: bible);
    await type(tester, 'texto');
    await tapAndSettle(tester, match('Juan 3:2-3'));
    await tapAndSettle(tester, inside(picker, keyed('version-8')));

    expect(find.text('Juan 3:2-3'), findsOneWidget);
    expect(keyed('passage-verse-3'), findsOneWidget);
    await tapAndSettle(tester, confirm);
    expect(titles(app, ServiceSection.reading), ['Juan 3:2-3 · XYZ']);
  });

  testWidgets('040 CA-11 a version that fails changes nothing', (tester) async {
    final app = await openPicker(tester);
    app.bible.damaged.add('8');
    await type(tester, 'texto');
    await tapAndSettle(tester, inside(picker, keyed('version-8')));
    expect(match('Juan 3:1'), findsOneWidget);
    await tapAndSettle(tester, match('Juan 3:1'));
    await tapAndSettle(tester, confirm);

    expect(titles(app, ServiceSection.reading), ['Juan 3:1 · ABC']);
  });

  testWidgets('040 CA-08 a late answer does not replace the last one', (
    tester,
  ) async {
    final bible = _GatedBible();
    final first = bible.gates['texto'] = Completer();
    final last = bible.gates['texto 4'] = Completer();
    await openPicker(tester, bible: bible);

    await tester.enterText(keyed('book-search'), 'texto');
    await tester.pump();
    await tester.enterText(keyed('book-search'), 'texto 4');
    await tester.pump();
    last.complete();
    await tester.pumpAndSettle();
    final count = find.textContaining(RegExp(r'\d versículos?$'));
    final shown = tester.widget<Text>(count).data;
    first.complete();
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(count).data, shown);
    expect(shown, isNot('6 versículos'));
  });

  testWidgets('040 CA-08 enter waits for the last search', (tester) async {
    final bible = _GatedBible();
    final gate = bible.gates['texto'] = Completer();
    await openPicker(tester, bible: bible);
    await tester.enterText(keyed('book-search'), 'texto');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(confirm, findsNothing);
    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Juan 3:1'), findsOneWidget);
  });

  testWidgets('040 CA-09 it works in the sermon and when changing', (
    tester,
  ) async {
    final sermon = await openPicker(tester, step: ServiceStep.sermon);
    await type(tester, 'texto');
    await enter(tester);
    await tapAndSettle(tester, confirm);
    expect(titles(sermon, ServiceSection.verses), ['Juan 3:1 · ABC']);

    final reading = ServiceApp(
      plan: const ServicePlan().withReading(passageOfJohn('1')),
    );
    await reading.open(tester);
    await openStep(tester, ServiceStep.reading);
    await tapAndSettle(tester, keyed('change-reading'));
    await type(tester, 'texto');
    await tapAndSettle(tester, match('Juan 3:4'));
    await tapAndSettle(tester, confirm);
    expect(titles(reading, ServiceSection.reading), ['Juan 3:4 · ABC']);
  });

  testWidgets('040 CA-10 the arrows mark results', (tester) async {
    await openPicker(tester);
    await type(tester, 'texto');
    await pressCommand(tester, LogicalKeyboardKey.arrowDown);
    expect(markedMatch('Juan 3:2-3'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(markedMatch('Juan 3:4'), findsOneWidget);
    for (var time = 0; time < 9; time++) {
      await pressCommand(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(markedMatch('Juan 4:4'), findsOneWidget);
    expect(
      tester.getRect(marked).bottom,
      lessThanOrEqualTo(tester.getRect(picker).bottom),
    );
    await pressCommand(tester, LogicalKeyboardKey.arrowUp);
    expect(markedMatch('Juan 4:2-3'), findsOneWidget);
  });

  testWidgets('040 CA-10 the reader says the citation and the text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openPicker(tester);
    await type(tester, 'texto');

    expect(
      find.bySemanticsLabel(RegExp(r'Juan 3:1\s+Juan 3, texto 1\.')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  for (final window in [narrowWindow, desktopWindow, const Size(1200, 760)]) {
    testWidgets('040 it fits in $window', (tester) async {
      await openPicker(tester, window: window);
      await type(tester, 'texto');
      expect(tester.takeException(), isNull);
      await enter(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
