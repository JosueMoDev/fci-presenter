import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/keyboard_state.dart';

import '../../support/fake_repositories.dart';
import '../../support/focus.dart';
import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';

const LogicalKeyboardKey _shift = LogicalKeyboardKey.shiftLeft;
const List<LogicalKeyboardKey> _arrows = [up, down, left, right];

void main() {
  Future<void> open(WidgetTester tester) => pumpLibraryApp(
    tester,
    songs: FakeSongRepository([longSongEntity, shortSongEntity]),
  );

  Future<void> go(
    WidgetTester tester,
    LogicalKeyboardKey arrow, {
    int repeats = 0,
  }) => tapKey(tester, arrow, holding: _shift, repeats: repeats);

  Finder tabOf(String name) => find.byKey(ValueKey('section-$name'));

  FocusNode? focused() => KeyboardState.focusedControl;

  testWidgets('032 CA-01 CA-04 the arrows start at the open tab', (
    tester,
  ) async {
    await open(tester);
    await go(tester, down);
    expect(isFocused(tabOf('songs')), isTrue);
    await go(tester, right);
    expect(isFocused(tabOf('bible')), isTrue);
    await go(tester, left);
    expect(isFocused(tabOf('songs')), isTrue);
  });

  testWidgets('032 CA-01 the rows are walked up and down', (tester) async {
    await open(tester);
    final buttons = find.byTooltip('Borrar');
    await tabTo(tester, buttons.first);
    await go(tester, down);
    expect(isFocused(buttons.last), isTrue);
    await go(tester, up);
    expect(isFocused(buttons.first), isTrue);
  });

  for (final section in ['songs', 'bible', 'service', 'settings']) {
    testWidgets('032 CA-02 CA-07 CA-08 all of $section is reached', (
      tester,
    ) async {
      await open(tester);
      await openContent(tester, longSong);
      await tapOn(tester, lineTile(2));
      final live = shownState(tester);
      await openSection(tester, section);

      final expected = {...await tabAround(tester)};
      final reached = <FocusNode>{};
      final pending = [expected.first];
      while (pending.isNotEmpty) {
        final start = pending.removeLast();
        if (!reached.add(start)) continue;
        for (final arrow in _arrows) {
          start.requestFocus();
          await tester.pumpAndSettle();
          await go(tester, arrow);
          expect(ringArea(tester), isNotNull);
          final next = FocusManager.instance.primaryFocus;
          if (next != null) pending.add(next);
        }
      }
      expect(expected.difference(reached), isEmpty);
      expect(shownState(tester), live);
    });
  }

  testWidgets('032 CA-03 at the edge the focus stays', (tester) async {
    await open(tester);
    await go(tester, down);
    final start = focused();
    for (final arrow in [up, left]) {
      await go(tester, arrow, repeats: 3);
      expect(focused(), start);
    }
  });

  testWidgets('032 CA-01 holding the arrow keeps moving', (tester) async {
    await open(tester);
    await go(tester, down);
    await go(tester, right, repeats: 2);
    expect(isFocused(tabOf('service')), isTrue);
  });

  testWidgets('032 CA-05 in a field with text the arrows select', (
    tester,
  ) async {
    await open(tester);
    await tapKey(tester, LogicalKeyboardKey.keyK, holding: command);
    final field = tester.state<EditableTextState>(
      find.byType(EditableText).first,
    );
    await tester.enterText(find.byType(EditableText).first, 'Doce');
    await tester.pumpAndSettle();
    await go(tester, left);
    expect(isWriting(tester), isTrue);
    expect(field.textEditingValue.selection.isCollapsed, isFalse);

    await tester.enterText(find.byType(EditableText).first, '');
    await tester.pumpAndSettle();
    await go(tester, up);
    expect(isWriting(tester), isFalse);
  });

  testWidgets('032 CA-06 the focus stays in a window', (tester) async {
    await open(tester);
    await tabTo(tester, find.byTooltip('Borrar').first);
    await tapKey(tester, enter);
    for (final arrow in [right, right, left, up, down]) {
      await go(tester, arrow);
      expect(
        tester
            .getRect(find.byType(AlertDialog))
            .contains(focused()?.rect.center ?? Offset.infinite),
        isTrue,
      );
    }
  });

  testWidgets('032 CA-07 only the arrows alone project', (tester) async {
    await open(tester);
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(2));
    for (final arrow in _arrows) {
      await go(tester, arrow);
      expect(liveText(tester), 'Doce, texto 2');
    }
    await press(tester, down);
    expect(liveText(tester), 'Doce, texto 3');
  });
}
