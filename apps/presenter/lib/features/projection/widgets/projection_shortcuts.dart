import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/focus_home.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/features/bible/ready_verse_provider.dart';
import 'package:presenter/features/files/slideshow_notifier.dart';
import 'package:presenter/features/projection/line_number_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/features/video/widgets/video_player_bar.dart';

class ProjectionShortcuts extends ConsumerWidget {
  const new({required this.child, super.key});

  static final Set<LogicalKeyboardKey> _arrows = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FocusScope(
    autofocus: true,
    onKeyEvent: (_, event) => _onKeyEvent(ref, event),
    child: Listener(
      onPointerDown: (_) {
        ref.read(pendingLineNumberProvider.notifier).discard();
        KeyboardState.focusedControl?.unfocus();
      },
      child: FocusHome(child: child),
    ),
  );

  KeyEventResult _onKeyEvent(WidgetRef ref, KeyEvent event) {
    if (event is KeyUpEvent || _isTyping || _hasModifier) {
      return KeyEventResult.ignored;
    }
    final action = _actionFor(ref, event);
    if (action == null) return KeyEventResult.ignored;
    if (event is KeyDownEvent) action();
    return KeyEventResult.handled;
  }

  VoidCallback? _actionFor(WidgetRef ref, KeyEvent event) {
    final projection = ref.read(projectionProvider.notifier);
    final lineNumber = ref.read(pendingLineNumberProvider.notifier);

    final isVerseReady = ref.read(isVerseReadyProvider);
    final isWritingNumber = ref.read(pendingLineNumberProvider) != null;

    VoidCallback discardingNumber(VoidCallback action) => () {
      lineNumber.discard();
      action();
    };

    final digit = _digitOf(event);
    if (digit != null) return () => lineNumber.addDigit(digit);

    if (KeyboardState.hasOnlyShift && _arrows.contains(event.logicalKey)) {
      return null;
    }
    final video = ref.read(videoProvider.notifier);
    final hasVideo = ref.read(videoProvider).clip != null;
    final hasSlideshow =
        generalSlideshowOf(ref.read(slideshowProvider)) != null;
    final isVideoGeneral =
        hasVideo && ref.read(projectionProvider).liveFragment?.video != null;
    return switch (event.logicalKey) {
      LogicalKeyboardKey.space
          when hasVideo && !KeyboardState.isButtonFocused =>
        video.toggle,
      LogicalKeyboardKey.space
          when hasSlideshow && !KeyboardState.isButtonFocused =>
        ref.read(slideshowProvider.notifier).toggle,
      LogicalKeyboardKey.arrowRight when isVideoGeneral && !isVerseReady =>
        discardingNumber(() => video.seekBy(videoStep)),
      LogicalKeyboardKey.arrowLeft when isVideoGeneral && !isVerseReady =>
        discardingNumber(() => video.seekBy(-videoStep)),
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowRight
          when !isVerseReady =>
        discardingNumber(projection.next),
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowLeft
          when !isVerseReady =>
        discardingNumber(projection.previous),
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter when isWritingNumber => lineNumber.confirm,
      LogicalKeyboardKey.escape when isWritingNumber => lineNumber.discard,
      LogicalKeyboardKey.escape => KeyboardState.focusedControl?.unfocus,
      _ => null,
    };
  }

  int? _digitOf(KeyEvent event) {
    final character = event.character;
    if (character == null || character.length != 1) return null;
    return int.tryParse(character);
  }

  bool get _isTyping =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  bool get _hasModifier {
    final keyboard = HardwareKeyboard.instance;
    return keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed;
  }
}
