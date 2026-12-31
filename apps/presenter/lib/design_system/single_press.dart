import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/keyboard_state.dart';

class SinglePress extends StatelessWidget {
  const new({required this.child, super.key});

  static final Set<LogicalKeyboardKey> _keys = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) =>
        _isHeld(event) ? KeyEventResult.handled : KeyEventResult.ignored,
    child: child,
  );

  bool _isHeld(KeyEvent event) =>
      event is KeyRepeatEvent &&
      _keys.contains(event.logicalKey) &&
      KeyboardState.focusedField == null;
}
