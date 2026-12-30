import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart' hide pumpPanel;

const LogicalKeyboardKey _right = LogicalKeyboardKey.arrowRight;
const LogicalKeyboardKey _left = LogicalKeyboardKey.arrowLeft;

void main() {
  final search = find.byType(TextField).first;

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ProjectionScreen)));

  LibrarySection section(WidgetTester tester) =>
      container(tester).read(workspaceProvider).section;

  bool isWriting(WidgetTester tester) => tester
      .stateList<EditableTextState>(find.byType(EditableText))
      .any((field) => field.widget.focusNode.hasFocus);

  Future<void> command(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    int repeats = 0,
  }) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyDownEvent(key);
    for (var repeat = 0; repeat < repeats; repeat++) {
      await tester.sendKeyRepeatEvent(key);
    }
    await tester.sendKeyUpEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
  }

  Future<void> pumpPanel(WidgetTester tester) => pumpLibraryApp(
    tester,
    songs: FakeSongRepository([shortSongEntity, longSongEntity]),
  );

  Future<ProjectionState> projectSong(WidgetTester tester) async {
    await pumpPanel(tester);
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(3));
    return shownState(tester);
  }

  testWidgets('CA-01 CA-02 the commands go through every tab and around', (
    tester,
  ) async {
    await pumpPanel(tester);
    const sections = LibrarySection.values;

    for (final expected in [...sections.skip(1), sections.first]) {
      await command(tester, _right);
      expect(section(tester), expected);
    }
    for (final expected in sections.reversed) {
      await command(tester, _left);
      expect(section(tester), expected);
    }
  });

  testWidgets('CA-03 a held key moves a single tab', (tester) async {
    await pumpPanel(tester);
    await command(tester, _right, repeats: 5);

    expect(section(tester), LibrarySection.bible);
  });

  testWidgets('CA-04 CA-05 the live line and the open content stay', (
    tester,
  ) async {
    final live = await projectSong(tester);

    for (final _ in LibrarySection.values) {
      await command(tester, _right);
      expect(shownState(tester), live);
    }
    expect(section(tester), LibrarySection.songs);
    expect(lineTile(1), findsOneWidget);

    await command(tester, _right);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(liveText(tester), 'Doce, texto 4');
    expect(section(tester), LibrarySection.bible);
  });

  testWidgets('CA-06 in a search with text they move the cursor', (
    tester,
  ) async {
    await pumpPanel(tester);
    await tester.enterText(search, 'tres');
    await tester.pumpAndSettle();
    int? cursor() =>
        tester.widget<TextField>(search).controller?.selection.extentOffset;

    await command(tester, _left);
    expect(cursor(), 0);
    await command(tester, _right);
    expect(cursor(), 4);
    expect(section(tester), LibrarySection.songs);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('CA-07 in an empty search they change the tab', (tester) async {
    await pumpPanel(tester);
    await tester.tap(search);
    await tester.pumpAndSettle();
    expect(isWriting(tester), isTrue);

    await command(tester, _right);
    expect(section(tester), LibrarySection.bible);
    expect(isWriting(tester), isFalse);

    await command(tester, _right);
    expect(section(tester), LibrarySection.announcements);
  });

  testWidgets('CA-08 an open window keeps the tab', (tester) async {
    await pumpPanel(tester);
    await openSection(tester, 'bible');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Génesis 1'));
    await tester.pumpAndSettle();

    for (final key in [_right, _left, _left]) {
      await command(tester, key);
    }

    expect(find.byType(PickerDialog), findsOneWidget);
    expect(section(tester), LibrarySection.bible);
  });

  testWidgets('CA-09 a half written number is discarded', (tester) async {
    final live = await projectSong(tester);
    await typeDigits(tester, '1');
    expect(container(tester).read(pendingLineNumberProvider), 1);

    await command(tester, _right);
    expect(container(tester).read(pendingLineNumberProvider), isNull);
    await press(tester, LogicalKeyboardKey.enter);

    expect(shownState(tester), live);
  });
}
