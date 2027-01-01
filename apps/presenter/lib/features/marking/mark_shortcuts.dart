import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/marking/mark_notifier.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class MarkShortcuts extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marks = ref.read(markProvider.notifier);
    ref
      ..listen(
        workspaceProvider.select((workspace) => workspace.section),
        (_, _) => marks.clear(),
      )
      ..listen(serviceStepProvider, (_, _) => marks.clear());
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _onKeyEvent(ref, event),
      child: Listener(onPointerDown: (_) => marks.clear(), child: child),
    );
  }

  KeyEventResult _onKeyEvent(WidgetRef ref, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final (action, repeats) = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => _onVertical(ref, 1),
      LogicalKeyboardKey.arrowUp => _onVertical(ref, -1),
      LogicalKeyboardKey.arrowRight => (_stepMove(ref, 1), false),
      LogicalKeyboardKey.arrowLeft => (_stepMove(ref, -1), false),
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter => (_onEnter(ref), false),
      LogicalKeyboardKey.backspace => (_removal(ref), false),
      LogicalKeyboardKey.escape => (_onEscape(ref), false),
      _ => (null, false),
    };
    if (action == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent || repeats) action();
    return KeyEventResult.handled;
  }

  (VoidCallback?, bool) _onVertical(WidgetRef ref, int step) {
    final marks = ref.read(markProvider.notifier);
    if (!marks.hasItems) return (null, false);
    if (KeyboardState.hasNoModifier && marks.isSearching) {
      return (() => marks.move(step), true);
    }
    if (KeyboardState.isEditingText) return (null, false);
    if (KeyboardState.hasOnlyCommand) {
      return (
        () {
          _leaveField(ref);
          marks.move(step);
        },
        true,
      );
    }
    final onMove = marks.marked?.onMove;
    return KeyboardState.hasOnlyOption && onMove != null
        ? (() => onMove(step), false)
        : (null, false);
  }

  VoidCallback? _stepMove(WidgetRef ref, int step) {
    final canMove =
        KeyboardState.hasOnlyOption &&
        !KeyboardState.isEditingText &&
        _isArrangingService(ref);
    if (!canMove) return null;
    return () {
      _leaveField(ref);
      ref.read(serviceStepProvider.notifier).move(step);
    };
  }

  VoidCallback? _onEnter(WidgetRef ref) {
    final marks = ref.read(markProvider.notifier);
    final isWriting = KeyboardState.focusedField != null;
    if (isWriting && !marks.isSearching) return null;
    final marked = marks.marked;
    if (marked == null) return null;
    if (KeyboardState.hasOnlyOption) return marked.onProject;
    if (KeyboardState.hasOnlyCommand) return marked.onAdd;
    final belongsToControl =
        !isWriting && FocusManager.instance.primaryFocus is! FocusScopeNode;
    return KeyboardState.hasNoModifier && !belongsToControl
        ? marked.onOpen
        : null;
  }

  VoidCallback? _removal(WidgetRef ref) =>
      KeyboardState.hasNoModifier && KeyboardState.focusedField == null
      ? ref.read(markProvider.notifier).marked?.onRemove
      : null;

  VoidCallback? _onEscape(WidgetRef ref) {
    if (!KeyboardState.hasNoModifier) return null;
    final field = KeyboardState.focusedField;
    if (field != null) {
      return _isArrangingService(ref) ? field.focusNode.unfocus : null;
    }
    if (ref.read(verseFocusProvider) != null) return null;
    final marks = ref.read(markProvider.notifier);
    return marks.marked == null ? _return(ref, marks) : marks.clear;
  }

  VoidCallback? _return(WidgetRef ref, MarkNotifier marks) {
    final workspace = ref.read(workspaceProvider);
    final content = workspace.content;
    if (content == null || workspace.section == LibrarySection.bible) {
      return null;
    }
    return () {
      if (ref.read(markProvider) == null) marks.id = content.origin;
      ref.read(workspaceProvider.notifier).close();
    };
  }

  bool _isArrangingService(WidgetRef ref) {
    final workspace = ref.read(workspaceProvider);
    return workspace.section == LibrarySection.service &&
        workspace.content == null;
  }

  void _leaveField(WidgetRef ref) {
    KeyboardState.focusedField?.focusNode.unfocus();
    ref.read(pendingLineNumberProvider.notifier).discard();
  }
}
