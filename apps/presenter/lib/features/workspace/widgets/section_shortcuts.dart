import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final field = _focusedField;
    final hasText = field != null && field.controller.text.isNotEmpty;
    if (step == 0 || event is KeyUpEvent || !_isCommand || hasText) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      field?.focusNode.unfocus();
      ref.read(pendingLineNumberProvider.notifier).discard();
      ref.read(workspaceProvider.notifier).move(step);
    }
    return KeyEventResult.handled;
  }

  EditableText? get _focusedField => FocusManager.instance.primaryFocus?.context
      ?.findAncestorWidgetOfExactType<EditableText>();

  bool get _isCommand {
    final keyboard = HardwareKeyboard.instance;
    return (keyboard.isMetaPressed || keyboard.isControlPressed) &&
        !keyboard.isAltPressed &&
        !keyboard.isShiftPressed;
  }
}
