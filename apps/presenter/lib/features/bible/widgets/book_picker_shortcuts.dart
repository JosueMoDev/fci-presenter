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
    super.key,
  });

  final VoidCallback onWrite;
  final ValueChanged<int> onMoveBook;
  final ValueChanged<int> onMoveChapter;
  final VoidCallback onOpen;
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
    if (KeyboardState.hasOnlyOption) {
      final step = switch (key) {
        LogicalKeyboardKey.arrowRight => 1,
        LogicalKeyboardKey.arrowLeft => -1,
        LogicalKeyboardKey.arrowDown => ChapterGrid.columns,
        LogicalKeyboardKey.arrowUp => -ChapterGrid.columns,
        _ => null,
      };
      return step == null ? null : () => onMoveChapter(step);
    }
    if (KeyboardState.hasOnlyCommand) {
      return key == LogicalKeyboardKey.keyK ? onWrite : null;
    }
    if (!KeyboardState.hasNoModifier) return null;
    final isFreshEnter =
        event is KeyDownEvent && KeyboardState.focusedField == null;
    return switch (key) {
      LogicalKeyboardKey.arrowDown => () => onMoveBook(1),
      LogicalKeyboardKey.arrowUp => () => onMoveBook(-1),
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter when isFreshEnter => onOpen,
      _ => null,
    };
  }
}
