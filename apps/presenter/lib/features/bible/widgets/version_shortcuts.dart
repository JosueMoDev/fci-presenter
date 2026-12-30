import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/use_bible_version.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class VersionShortcuts extends ConsumerWidget {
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
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowLeft => -1,
      _ => 0,
    };
    final canChange =
        KeyboardState.hasOnlyOption &&
        !KeyboardState.isEditingText &&
        ref.read(workspaceProvider).section == LibrarySection.bible;
    if (step == 0 || event is KeyUpEvent || !canChange) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _change(context, ref, step);
    return KeyEventResult.handled;
  }

  void _change(BuildContext context, WidgetRef ref, int step) {
    final state = ref.read(bibleProvider);
    final current = state.version;
    final versions = state.versions;
    if (current == null || versions.length < 2) return;
    final next = (versions.indexOf(current) + step) % versions.length;
    unawaited(useBibleVersion(context, ref, versions[next]));
  }
}
