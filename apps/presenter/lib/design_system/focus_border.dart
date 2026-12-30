import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

extension FocusBorder on ButtonStyle {
  static const double _width = 2;

  ButtonStyle withFocusBorder(BuildContext context) {
    final focused = BorderSide(color: context.palette.text, width: _width);
    return copyWith(
      side: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? focused
            : side?.resolve(states),
      ),
    );
  }
}
