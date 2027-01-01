import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const LogicalKeyboardKey _enter = LogicalKeyboardKey.enter;
const LogicalKeyboardKey _down = LogicalKeyboardKey.arrowDown;

void main() {
  final search = find.byKey(const ValueKey('bible-search'));
  final nothingLive = find.text('Nada en vivo');

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PresenterApp)));

  String? chapter(WidgetTester tester) =>
      container(tester).read(bibleProvider).chapter?.title;

  LibrarySection section(WidgetTester tester) =>
      container(tester).read(workspaceProvider).section;

  List<ProjectableContent> plan(WidgetTester tester) => [
    for (final item in container(tester).read(servicePlanProvider).items)
      item.content,
  ];

  Future<void> command(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    int repeats = 0,
  }) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyDownEvent(key);
    await tester.pumpAndSettle();
    for (var repeat = 0; repeat < repeats; repeat++) {
      await tester.sendKeyRepeatEvent(key);
    }
    await tester.sendKeyUpEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
  }

  Future<void> clear(WidgetTester tester) =>
      command(tester, LogicalKeyboardKey.backspace);

  Future<void> openPanel(WidgetTester tester) => pumpLibraryApp(
    tester,
    bible: FakeBible(settings: FakeBible.ready),
    songs: FakeSongRepository([longSongEntity, shortSongEntity]),
  );

  Future<void> openChapter(WidgetTester tester, String text) async {
    await openSection(tester, 'bible');
    await tester.enterText(search, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<void> projectVerse(WidgetTester tester, String text) async {
    await openChapter(tester, text);
    await press(tester, _enter);
    expect(liveText(tester), isNotNull);
  }

  Future<void> projectSong(WidgetTester tester) async {
    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
  }

  final ways = <String, Future<void> Function(WidgetTester)>{
    'the button': (tester) => tapText(tester, 'Limpiar'),
    'the command': clear,
  };
  for (final MapEntry(key: name, value: use) in ways.entries) {
    testWidgets('CA-01 CA-02 $name clears the verse and returns to Genesis', (
      tester,
    ) async {
      await openPanel(tester);
      await projectVerse(tester, 'juan 3 4');
      expect(nothingLive, findsNothing);

      await use(tester);

      expect(shownState(tester), const ProjectionState());
      expect(nothingLive, findsOneWidget);
      expect(chapter(tester), 'Génesis 1');
      expect(container(tester).read(verseFocusProvider), isNull);
      expect(section(tester), LibrarySection.bible);
    });
  }

  testWidgets('CA-02 a verse of Genesis 1 also loses its mark', (tester) async {
    await openPanel(tester);
    await projectVerse(tester, 'genesis 1 4');
    await clear(tester);

    expect(chapter(tester), 'Génesis 1');
    expect(container(tester).read(bibleProvider).selection, isNull);
  });

  testWidgets('CA-03 a song returns to its list and the Bible stays', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    await projectSong(tester);
    await clear(tester);

    expect(shownState(tester), const ProjectionState());
    expect(lineTile(3), findsNothing);
    expect(find.byKey(const ValueKey('open-song')), findsOneWidget);
    expect(chapter(tester), 'Juan 3');
  });

  testWidgets('CA-04 what was prepared apart stays open', (tester) async {
    await openPanel(tester);
    await projectVerse(tester, 'juan 3 4');
    await openChapter(tester, 'marcos 2');
    await clear(tester);
    expect(shownState(tester), const ProjectionState());
    expect(chapter(tester), 'Marcos 2');

    await projectSong(tester);
    await openContent(tester, shortSong);
    await clear(tester);
    expect(shownState(tester), const ProjectionState());
    expect(lineTile(3), findsOneWidget);
  });

  testWidgets('CA-05 with nothing live it clears the visible tab', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    await openSection(tester, 'songs');
    await openContent(tester, longSong);

    await clear(tester);
    expect(lineTile(1), findsNothing);
    expect(chapter(tester), 'Juan 3');

    await openSection(tester, 'bible');
    await clear(tester);
    expect(chapter(tester), 'Génesis 1');
    expect(shownState(tester), const ProjectionState());
  });

  testWidgets('CA-06 nothing comes back after clearing', (tester) async {
    await openPanel(tester);
    await projectVerse(tester, 'juan 3 4');
    await pressHideText(tester);
    await clear(tester);
    expect(shownState(tester).mode, ProjectionMode.normal);

    await press(tester, _down);
    await press(tester, _enter);
    await pressHideText(tester);
    await pressHideText(tester);
    expect(shownState(tester), const ProjectionState());
  });

  testWidgets('CA-06 a half written number is discarded', (tester) async {
    await openPanel(tester);
    await projectSong(tester);
    await typeDigits(tester, '1');
    await clear(tester);

    expect(container(tester).read(pendingLineNumberProvider), isNull);
  });

  testWidgets('CA-07 the service keeps every item in its order', (
    tester,
  ) async {
    await openPanel(tester);
    for (final verse in ['juan 3 4', 'marcos 2 1']) {
      await openChapter(tester, verse);
      await command(tester, _enter);
    }
    final before = plan(tester);
    expect(before, hasLength(2));
    await openSection(tester, 'service');
    await openServiceStep(tester, ServiceStep.sermon);
    await tapText(tester, 'Juan 3:4 · ABC');
    await press(tester, _enter);
    expect(liveText(tester), 'Juan 3, texto 4.');

    await clear(tester);

    expect(shownState(tester), const ProjectionState());
    expect(plan(tester), before);
    expect(section(tester), LibrarySection.service);
    expect(find.text('Juan 3:4 · ABC'), findsOneWidget);
    expect(find.text('Marcos 2:1 · ABC'), findsOneWidget);
    expect(chapter(tester), 'Génesis 1');

    await clear(tester);
    expect(plan(tester), before);
  });

  testWidgets('CA-07 the version stays', (tester) async {
    await openPanel(tester);
    await projectVerse(tester, 'juan 3');
    await tester.tap(find.byKey(const ValueKey('version-8')));
    await tester.pumpAndSettle();
    await clear(tester);

    expect(container(tester).read(bibleProvider).version?.id, '8');
  });

  testWidgets('CA-09 a field with text and an open window keep it live', (
    tester,
  ) async {
    await openPanel(tester);
    await projectVerse(tester, 'juan 3 4');
    final live = shownState(tester);

    await tester.enterText(search, 'marcos');
    await tester.pumpAndSettle();
    await clear(tester);
    expect(tester.widget<TextField>(search).controller?.text, isEmpty);
    expect(shownState(tester), live);

    await command(tester, LogicalKeyboardKey.keyL);
    expect(find.byType(PickerDialog), findsOneWidget);
    await clear(tester);
    expect(shownState(tester), live);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a held key clears once', (tester) async {
    await openPanel(tester);
    await openChapter(tester, 'marcos 2');
    await projectSong(tester);
    await openSection(tester, 'bible');
    await command(tester, LogicalKeyboardKey.backspace, repeats: 4);

    expect(shownState(tester), const ProjectionState());
    expect(chapter(tester), 'Marcos 2');
  });

  testWidgets('CA-11 the letter T does nothing', (tester) async {
    await openPanel(tester);
    await projectSong(tester);
    final live = shownState(tester);
    await press(tester, LogicalKeyboardKey.keyT, character: 't');

    expect(shownState(tester), live);
  });

  testWidgets('CA-11 option hides the text and brings it back', (tester) async {
    await openPanel(tester);
    await projectSong(tester);
    final live = shownState(tester);

    await pressHideText(tester, repeats: 3);
    expect(shownState(tester), live.copyWith(mode: ProjectionMode.textHidden));
    await pressHideText(tester);
    expect(shownState(tester), live);
    await pressHideText(tester);
    await pressHideText(tester);
    expect(shownState(tester), live);
    expect(lineTile(3), findsOneWidget);
  });

  testWidgets('CA-11 a field with text and an open window ignore option', (
    tester,
  ) async {
    await openPanel(tester);
    await projectVerse(tester, 'juan 3 4');
    final live = shownState(tester);

    await tester.enterText(search, 'juan marcos');
    await tester.pumpAndSettle();
    await pressHideText(tester);
    expect(tester.widget<TextField>(search).controller?.text, 'juan ');
    await command(tester, LogicalKeyboardKey.keyL);
    await pressHideText(tester);
    expect(shownState(tester), live);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('CA-10 there is no black screen button', (tester) async {
    await openPanel(tester);

    expect(find.text('Pantalla negra'), findsNothing);
    expect(find.text('Solo fondo'), findsOneWidget);
  });
}
