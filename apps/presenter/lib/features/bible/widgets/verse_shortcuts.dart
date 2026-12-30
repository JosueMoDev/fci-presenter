import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/bible/add_verse_to_service.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/ready_verse_provider.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';

class VerseShortcuts extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => _onKeyEvent(context, ref, event),
    child: child,
  );

  KeyEventResult _onKeyEvent(
    BuildContext context,
    WidgetRef ref,
    KeyEvent event,
  ) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowLeft => -1,
      _ => 0,
    };
    if (step != 0 && KeyboardState.hasNoModifier) {
      return _run(event, _projection(ref, step));
    }
    return switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp => _run(
        event,
        _movement(ref, step),
        repeats: true,
      ),
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter => _run(event, _onEnter(context, ref)),
      LogicalKeyboardKey.escape
          when KeyboardState.hasNoModifier &&
              KeyboardState.focusedField == null =>
        _run(event, ref.read(verseFocusProvider.notifier).clear),
      _ => KeyEventResult.ignored,
    };
  }

  KeyEventResult _run(
    KeyEvent event,
    VoidCallback? action, {
    bool repeats = false,
  }) {
    if (action == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent || repeats) action();
    return KeyEventResult.handled;
  }

  VoidCallback? _projection(WidgetRef ref, int step) {
    final canProject =
        KeyboardState.focusedField == null && ref.read(isVerseReadyProvider);
    if (!canProject) return null;
    return () {
      ref.read(pendingLineNumberProvider.notifier).discard();
      ref.read(bibleProvider.notifier).projectFocused(step: step);
    };
  }

  VoidCallback? _movement(WidgetRef ref, int step) {
    final canMove =
        KeyboardState.hasOnlyCommand &&
        !KeyboardState.isEditingText &&
        _visibleChapter(ref) != null;
    if (!canMove) return null;
    return () {
      KeyboardState.focusedField?.focusNode.unfocus();
      ref.read(pendingLineNumberProvider.notifier).discard();
      final bible = ref.read(bibleProvider.notifier);
      if (!bible.releaseRange()) bible.moveFocus(step);
    };
  }

  VoidCallback? _onEnter(BuildContext context, WidgetRef ref) {
    if (KeyboardState.focusedField != null) return null;
    final adds = KeyboardState.hasOnlyCommand;
    if (!adds && !KeyboardState.hasNoModifier) return null;
    final chapter = _visibleChapter(ref);
    if (chapter == null) return null;
    return () {
      final verse = ref.read(verseFocusProvider);
      if (verse == null) return;
      adds
          ? addVerseToService(context, ref, chapter, verse)
          : ref.read(bibleProvider.notifier).projectFocused();
    };
  }

  BibleChapter? _visibleChapter(WidgetRef ref) =>
      ref.read(openContentProvider)?.origin.module == BibleChapter.module
      ? ref.read(bibleProvider).chapter
      : null;
}
