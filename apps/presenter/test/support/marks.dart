import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const LogicalKeyboardKey command = LogicalKeyboardKey.metaLeft;
const LogicalKeyboardKey option = LogicalKeyboardKey.altLeft;
const LogicalKeyboardKey down = LogicalKeyboardKey.arrowDown;
const LogicalKeyboardKey up = LogicalKeyboardKey.arrowUp;
const LogicalKeyboardKey left = LogicalKeyboardKey.arrowLeft;
const LogicalKeyboardKey right = LogicalKeyboardKey.arrowRight;
const LogicalKeyboardKey enter = LogicalKeyboardKey.enter;
const LogicalKeyboardKey escapeKey = LogicalKeyboardKey.escape;
const LogicalKeyboardKey delete = LogicalKeyboardKey.backspace;

final Finder mark = find.byKey(const ValueKey('marked-item'));

Finder markOn(Finder content) => find.descendant(of: mark, matching: content);

void expectMarked(Finder content) {
  expect(mark, findsOneWidget);
  expect(markOn(content), findsOneWidget);
}

Color? markColor(WidgetTester tester) =>
    switch (tester.widget<DecoratedBox>(mark).decoration) {
      BoxDecoration(border: Border(:final top)) => top.color,
      _ => null,
    };

Future<void> tapKey(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  LogicalKeyboardKey? holding,
  int repeats = 0,
}) async {
  if (holding != null) await tester.sendKeyDownEvent(holding);
  await tester.sendKeyDownEvent(key);
  for (var repeat = 0; repeat < repeats; repeat++) {
    await tester.sendKeyRepeatEvent(key);
  }
  await tester.sendKeyUpEvent(key);
  if (holding != null) await tester.sendKeyUpEvent(holding);
  await tester.pumpAndSettle();
}

bool isWriting(WidgetTester tester) => tester
    .stateList<EditableTextState>(find.byType(EditableText))
    .any((field) => field.widget.focusNode.hasFocus);
