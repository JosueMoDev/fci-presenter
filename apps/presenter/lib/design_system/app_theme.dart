import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

abstract final class AppTheme {
  static const family = 'Inter';

  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Spacing.controlRadius),
  );

  static const _controlSize = Size(0, Spacing.controlHeight);

  static final ThemeData dark = _themeFor(AppPalette.dark, Brightness.dark);
  static final ThemeData light = _themeFor(AppPalette.light, Brightness.light);

  static ThemeData _themeFor(AppPalette palette, Brightness brightness) =>
      ThemeData(
        extensions: [palette],
        fontFamily: family,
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
          style: FilledButton.styleFrom(
            shape: _controlShape,
            minimumSize: _controlSize,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.standard,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: _controlShape,
            minimumSize: _controlSize,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.standard,
            foregroundColor: palette.text,
            backgroundColor: palette.raised,
            side: BorderSide(color: palette.border),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            shape: _controlShape,
            minimumSize: _controlSize,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.standard,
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
