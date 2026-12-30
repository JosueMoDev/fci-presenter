import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

import '../../support/fake_bible.dart';
import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

const LogicalKeyboardKey _right = LogicalKeyboardKey.arrowRight;
const LogicalKeyboardKey _left = LogicalKeyboardKey.arrowLeft;
const _third = BibleVersion(id: '9', abbreviation: 'TRE', title: 'Tercera');

void main() {
  final search = find.byKey(const ValueKey('bible-search'));
  late FakeBible bible;

  setUp(
    () => bible = FakeBible(
      settings: FakeBible.ready,
      available: const [FakeBible.version, FakeBible.other, _third],
    ),
  );

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PresenterApp)));

  BibleState state(WidgetTester tester) =>
      container(tester).read(bibleProvider);

  String? version(WidgetTester tester) => state(tester).version?.id;

  Future<void> change(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    int repeats = 0,
  }) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(key);
    await tester.pumpAndSettle();
    for (var repeat = 0; repeat < repeats; repeat++) {
      await tester.sendKeyRepeatEvent(key);
      await tester.pumpAndSettle();
    }
    await tester.sendKeyUpEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
  }

  Future<void> openPanel(WidgetTester tester) async {
    await pumpLibraryApp(
      tester,
      bible: bible,
      songs: FakeSongRepository([longSongEntity]),
    );
    await openSection(tester, 'bible');
  }

  Future<void> openChapter(WidgetTester tester, String text) async {
    await tester.enterText(search, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('CA-01 the commands go through the versions and around', (
    tester,
  ) async {
    await openPanel(tester);
    for (final expected in ['8', '9', '7']) {
      await change(tester, _right);
      expect(version(tester), expected);
    }
    for (final expected in ['9', '8', '7']) {
      await change(tester, _left);
      expect(version(tester), expected);
    }
    expect(
      container(tester).read(workspaceProvider).section,
      LibrarySection.bible,
    );
  });

  testWidgets('CA-01 versions and tabs never get mixed', (tester) async {
    LibrarySection section() =>
        container(tester).read(workspaceProvider).section;
    await openPanel(tester);

    await change(tester, _right);
    expect((section(), version(tester)), (LibrarySection.bible, '8'));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(_right);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect((section(), version(tester)), (LibrarySection.bible, '8'));

    await tester.sendKeyEvent(_right);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect((section(), version(tester)), (LibrarySection.announcements, '8'));
  });

  testWidgets('CA-02 the chapter and the marked verse stay', (tester) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3 4');
    await change(tester, _right);

    expect(state(tester).chapter?.title, 'Juan 3');
    expect(state(tester).chapter?.version.id, '8');
    expect(container(tester).read(verseFocusProvider), 4);
    expect(liveText(tester), isNull);
  });

  testWidgets('CA-03 a live verse changes and a live song stays', (
    tester,
  ) async {
    await openPanel(tester);
    await openChapter(tester, 'juan 3');
    await press(tester, LogicalKeyboardKey.enter);
    await change(tester, _right);
    expect(shownState(tester).liveFragment?.citation, 'Juan 3:1 · XYZ');

    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    final live = shownState(tester);
    await openSection(tester, 'bible');
    await change(tester, _right);
    expect(version(tester), '9');
    expect(shownState(tester), live);
  });

  testWidgets('CA-04 a missing verse is explained and stays live', (
    tester,
  ) async {
    bible.omittedVerses['8'] = {4};
    await openPanel(tester);
    await openChapter(tester, 'juan 3 4');
    await press(tester, LogicalKeyboardKey.enter);
    await change(tester, _right);

    expect(find.textContaining('Ese versículo no está en XYZ'), findsOneWidget);
    expect(shownState(tester).liveFragment?.citation, 'Juan 3:4 · ABC');
  });

  testWidgets('CA-05 a held key changes a single version', (tester) async {
    await openPanel(tester);
    await change(tester, _right, repeats: 4);

    expect(version(tester), '8');
  });

  testWidgets(
    'CA-06 with text they jump words and in an empty search they change',
    (tester) async {
      await openPanel(tester);
      await tester.tap(search);
      await tester.pumpAndSettle();
      await change(tester, _right);
      expect(version(tester), '8');

      await tester.enterText(search, 'juan');
      await tester.pumpAndSettle();
      await change(tester, _left);
      final selection = tester.widget<TextField>(search).controller?.selection;
      expect(selection, const TextSelection.collapsed(offset: 0));
      expect(version(tester), '8');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('CA-07 other tabs and open windows ignore them', (tester) async {
    await openPanel(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Génesis 1'));
    await tester.pumpAndSettle();
    await change(tester, _right);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    for (final section in ['songs', 'service', 'settings']) {
      await openSection(tester, section);
      await change(tester, _right);
    }
    expect(version(tester), '7');
  });

  testWidgets('CA-08 a single version stays', (tester) async {
    bible = FakeBible(
      settings: FakeBible.ready,
      available: const [FakeBible.version],
    );
    await openPanel(tester);
    final before = state(tester);
    await change(tester, _right);

    expect(state(tester), same(before));
  });
}
