import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/projection/clear_screen.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class ScreenShortcuts extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => _onKeyEvent(ref, event),
    child: child,
  );

  KeyEventResult _onKeyEvent(WidgetRef ref, KeyEvent event) {
    final isDelete =
        event.logicalKey == LogicalKeyboardKey.backspace &&
        event is! KeyUpEvent &&
        !KeyboardState.isEditingText;
    if (!isDelete) return KeyEventResult.ignored;
    if (KeyboardState.hasOnlyCommand) {
      if (event is KeyDownEvent) clearScreen(ref);
      return KeyEventResult.handled;
    }
    if (KeyboardState.hasOnlyOption) {
      if (event is KeyDownEvent) _toggleText(ref);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _toggleText(WidgetRef ref) {
    ref.read(pendingLineNumberProvider.notifier).discard();
    ref.read(projectionProvider.notifier).toggleMode(ProjectionMode.textHidden);
  }
}
