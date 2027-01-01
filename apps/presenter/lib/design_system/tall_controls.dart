import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class TallControls extends StatelessWidget {
  const new({required this.child, super.key});

  static const _height = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, Spacing.tallControlHeight)),
  );

  static const fieldStyle = TextStyle(fontSize: 14, height: 20 / 14);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: _height.merge(theme.filledButtonTheme.style),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: _height.merge(theme.outlinedButtonTheme.style),
        ),
        textButtonTheme: TextButtonThemeData(
          style: _height.merge(theme.textButtonTheme.style),
        ),
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          hintStyle: fieldStyle.copyWith(color: context.palette.mutedText),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 12,
          ),
          constraints: const BoxConstraints(
            minHeight: Spacing.tallControlHeight,
          ),
        ),
      ),
      child: child,
    );
  }
}
