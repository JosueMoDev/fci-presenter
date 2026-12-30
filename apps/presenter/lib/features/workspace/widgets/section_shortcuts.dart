import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class SectionShortcuts extends ConsumerWidget {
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
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowLeft => -1,
      _ => 0,
    };
    final canMove =
        KeyboardState.hasOnlyCommand && !KeyboardState.isEditingText;
    if (step == 0 || event is KeyUpEvent || !canMove) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      KeyboardState.focusedField?.focusNode.unfocus();
      ref.read(pendingLineNumberProvider.notifier).discard();
      ref.read(workspaceProvider.notifier).move(step);
    }
    return KeyEventResult.handled;
  }
}
