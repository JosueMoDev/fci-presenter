import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/keyboard_state.dart';

class FocusArrows extends StatelessWidget {
  const new({required this.child, this.onStart, super.key});

  static final Map<LogicalKeyboardKey, TraversalDirection> _directions = {
    LogicalKeyboardKey.arrowUp: TraversalDirection.up,
    LogicalKeyboardKey.arrowDown: TraversalDirection.down,
    LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
    LogicalKeyboardKey.arrowRight: TraversalDirection.right,
  };

  final VoidCallback? onStart;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => _onKeyEvent(event),
    child: child,
  );

  KeyEventResult _onKeyEvent(KeyEvent event) {
    final direction = _directions[event.logicalKey];
    final isMove =
        direction != null &&
        event is! KeyUpEvent &&
        KeyboardState.hasOnlyShift &&
        !KeyboardState.isEditingText;
    if (!isMove) return KeyEventResult.ignored;
    _move(direction);
    return KeyEventResult.handled;
  }

  void _move(TraversalDirection direction) {
    final focused = FocusManager.instance.primaryFocus;
    if (focused is! FocusScopeNode) {
      focused?.focusInDirection(direction);
      return;
    }
    final start = onStart;
    if (start == null) {
      focused.nextFocus();
    } else {
      start();
    }
  }
}
