import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

abstract final class AppTheme {
  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Spacing.controlRadius),
  );

  static final ThemeData dark = _themeFor(AppPalette.dark, Brightness.dark);
  static final ThemeData light = _themeFor(AppPalette.light, Brightness.light);

  static ThemeData _themeFor(AppPalette palette, Brightness brightness) =>
      ThemeData(
        extensions: [palette],
        scaffoldBackgroundColor: palette.background,
        textTheme: const TextTheme(
          titleMedium: TextStyle(fontWeight: FontWeight.w400),
          labelLarge: TextStyle(fontWeight: FontWeight.w400),
        ),
        dividerTheme: DividerThemeData(
          color: palette.border,
          space: 1,
          thickness: 1,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: palette.accent,
          brightness: brightness,
          primary: palette.accent,
          onPrimary: palette.onAccent,
          surface: palette.panel,
          onSurface: palette.text,
          onSurfaceVariant: palette.mutedText,
          outline: palette.border,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(shape: _controlShape),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: _controlShape,
            foregroundColor: palette.text,
            backgroundColor: palette.raised,
            side: BorderSide(color: palette.border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: palette.background,
          isDense: true,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Spacing.controlRadius),
            borderSide: BorderSide(color: palette.fieldBorder),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Spacing.controlRadius),
          ),
        ),
      );
}
