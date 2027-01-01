import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/service_plan/writing/points_writing.dart';
import 'package:presenter/features/service_plan/writing/styled_controller.dart';

class WrittenLineField extends StatelessWidget {
  const new({
    required this.writing,
    required this.index,
    required this.onLeave,
    super.key,
  });

  static const double _numberWidth = 34;
  static const double _bulletWidth = 56;
  static const double _bulletSize = 5;

  final PointsWriting writing;
  final int index;
  final VoidCallback onLeave;

  OutlineLine get _line => writing.lines[index];

  @override
  Widget build(BuildContext context) {
    final (:controller, :focus) = writing.lineOf(_line);
    final isSubpoint = _line.isSubpoint;
    final number = writing.numberOf(index);
    final style = TextStyle(
      color: isSubpoint
          ? context.palette.text.withValues(alpha: 0.8)
          : context.palette.text,
      fontSize: isSubpoint ? 15 : 17,
      fontWeight: isSubpoint ? FontWeight.w400 : FontWeight.w500,
      height: 22 / (isSubpoint ? 15 : 17),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: isSubpoint
                ? _bullet(context)
                : SizedBox(
                    width: _numberWidth,
                    child: Text(
                      '$number.',
                      style: style.copyWith(
                        color: context.palette.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
          Expanded(
            child: Semantics(
              label: isSubpoint
                  ? 'Subpunto del punto $number'
                  : 'Punto $number',
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: (_, event) => _onKeyEvent(event, controller, focus),
                child: TextField(
                  key: ValueKey('written-line-$index'),
                  controller: controller,
                  focusNode: focus,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: style,
                  inputFormatters: [_PastedLines(writing, _line.id)],
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    constraints: const BoxConstraints(),
                    contentPadding: EdgeInsets.zero,
                    hintText: writing.lines.length == 1
                        ? 'Escribe o pega los puntos'
                        : null,
                    hintStyle: style.copyWith(
                      color: context.palette.mutedText,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(BuildContext context) => Container(
    width: _bulletWidth,
    height: 22,
    alignment: const Alignment(0.45, 0),
    child: SizedBox.square(
      dimension: _bulletSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.palette.mutedText,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );

  KeyEventResult _onKeyEvent(
    KeyEvent event,
    StyledController controller,
    FocusNode focus,
  ) {
    if (event is KeyUpEvent || controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final action = keyboard.isMetaPressed || keyboard.isControlPressed
        ? _commandFor(event.logicalKey)
        : keyboard.isAltPressed
        ? null
        : _actionFor(event.logicalKey, controller, focus);
    if (action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  VoidCallback? _commandFor(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.keyB => () => writing.toggle(TextFormat.bold),
    LogicalKeyboardKey.keyI => () => writing.toggle(TextFormat.italic),
    _ => null,
  };

  VoidCallback? _actionFor(
    LogicalKeyboardKey key,
    StyledController controller,
    FocusNode focus,
  ) {
    final isShifted = HardwareKeyboard.instance.isShiftPressed;
    final selection = controller.selection;
    final isAtStart = selection.isCollapsed && selection.start == 0;
    final isAtEnd =
        selection.isCollapsed && selection.end == controller.text.length;
    return switch (key) {
      LogicalKeyboardKey.tab => () => writing.level(isSubpoint: !isShifted),
      LogicalKeyboardKey.escape => onLeave,
      LogicalKeyboardKey.enter ||
      LogicalKeyboardKey.numpadEnter => writing.breakLine,
      LogicalKeyboardKey.backspace when isAtStart && index > 0 =>
        writing.joinWithPrevious,
      LogicalKeyboardKey.delete when isAtEnd => writing.joinWithNext,
      _ when isShifted => null,
      LogicalKeyboardKey.arrowUp when _isOnEdge(focus, controller, -1) =>
        () => writing.goToLine(-1, atStart: false),
      LogicalKeyboardKey.arrowDown when _isOnEdge(focus, controller, 1) =>
        () => writing.goToLine(1, atStart: false),
      LogicalKeyboardKey.arrowLeft when isAtStart => () => writing.goToLine(
        -1,
        atStart: false,
      ),
      LogicalKeyboardKey.arrowRight when isAtEnd => () => writing.goToLine(
        1,
        atStart: true,
      ),
      _ => null,
    };
  }

  bool _isOnEdge(FocusNode focus, StyledController controller, int step) {
    final target = index + step;
    if (target < 0 || target >= writing.lines.length) return false;
    final field = focus.context
        ?.findAncestorStateOfType<EditableTextState>()
        ?.renderEditable;
    if (field == null || !controller.selection.isValid) return false;
    final caret = field.getLocalRectForCaret(controller.selection.extent);
    final half = field.preferredLineHeight / 2;
    return step < 0
        ? caret.center.dy < half * 2
        : caret.center.dy > field.size.height - half * 2;
  }
}

class _PastedLines extends TextInputFormatter {
  const new(this.writing, this.id);

  final PointsWriting writing;
  final String id;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue next,
  ) {
    if (!next.text.contains('\n') && !next.text.contains('\r')) return next;
    final replaced = old.selection.isValid
        ? old.selection
        : TextSelection.collapsed(offset: old.text.length);
    final end = next.text.length - (old.text.length - replaced.end);
    final written = end < replaced.start
        ? next.text
        : next.text.substring(replaced.start, end);
    scheduleMicrotask(() {
      if (written.trim().isEmpty) {
        writing.breakLine();
      } else {
        writing.paste(id, replaced, written);
      }
    });
    return old;
  }
}
