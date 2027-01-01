import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/bible/widgets/chapter_grid.dart';

class BookPickerShortcuts extends StatelessWidget {
  const new({
    required this.onWrite,
    required this.onMoveBook,
    required this.onMoveChapter,
    required this.onOpen,
    required this.child,
    this.onMoveVerse,
    this.onMoveMatch,
    this.onConfirm,
    super.key,
  });

  final VoidCallback onWrite;
  final ValueChanged<int> onMoveBook;
  final ValueChanged<int> onMoveChapter;
  final VoidCallback onOpen;
  final ValueChanged<int>? onMoveVerse;
  final ValueChanged<int>? onMoveMatch;
  final VoidCallback? onConfirm;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => _onKeyEvent(event),
    child: child,
  );

  KeyEventResult _onKeyEvent(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final action = _actionFor(event);
    if (action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  VoidCallback? _actionFor(KeyEvent event) {
    final key = event.logicalKey;
    final step = switch (key) {
      LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowDown => ChapterGrid.columns,
      LogicalKeyboardKey.arrowUp => -ChapterGrid.columns,
      _ => null,
    };
    if (KeyboardState.hasOnlyOption) {
      return step == null ? null : () => onMoveChapter(step);
    }
    if (KeyboardState.hasOnlyCommand) {
      final moveMatch = onMoveMatch;
      return switch (key) {
        LogicalKeyboardKey.arrowDown when moveMatch != null => () => moveMatch(
          1,
        ),
        LogicalKeyboardKey.arrowUp when moveMatch != null => () => moveMatch(
          -1,
        ),
        LogicalKeyboardKey.keyK => onWrite,
        LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter => onConfirm,
        _ => null,
      };
    }
    if (!KeyboardState.hasNoModifier) return null;
    final moveVerse = onMoveVerse;
    if (moveVerse != null && step != null) return () => moveVerse(step);
    final isFreshEnter =
        event is KeyDownEvent &&
        KeyboardState.focusedField == null &&
        !KeyboardState.isButtonFocused;
    return switch (key) {
      LogicalKeyboardKey.arrowDown => () => onMoveBook(1),
      LogicalKeyboardKey.arrowUp => () => onMoveBook(-1),
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter when isFreshEnter => onOpen,
      _ => null,
    };
  }
}
