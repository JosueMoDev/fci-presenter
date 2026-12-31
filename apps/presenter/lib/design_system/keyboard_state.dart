import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract final class KeyboardState {
  static HardwareKeyboard get _keyboard => HardwareKeyboard.instance;

  static EditableText? get focusedField => FocusManager
      .instance
      .primaryFocus
      ?.context
      ?.findAncestorWidgetOfExactType<EditableText>();

  static FocusNode? get focusedControl {
    final focused = FocusManager.instance.primaryFocus;
    return focused is FocusScopeNode || focusedField != null ? null : focused;
  }

  static bool get isButtonFocused {
    final context = focusedControl?.context;
    return context != null &&
        Actions.maybeFind<ActivateIntent>(context) != null;
  }

  static bool get isEditingText =>
      focusedField?.controller.text.isNotEmpty ?? false;

  static bool get hasOnlyCommand =>
      _hasCommand && !_keyboard.isAltPressed && !_keyboard.isShiftPressed;

  static bool get hasOnlyOption =>
      _keyboard.isAltPressed && !_hasCommand && !_keyboard.isShiftPressed;

  static bool get hasOnlyShift =>
      _keyboard.isShiftPressed && !_hasCommand && !_keyboard.isAltPressed;

  static bool get hasNoModifier =>
      !_hasCommand && !_keyboard.isAltPressed && !_keyboard.isShiftPressed;

  static bool get _hasCommand =>
      _keyboard.isMetaPressed || _keyboard.isControlPressed;
}
