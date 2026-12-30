import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';

abstract final class AppTheme {
  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Spacing.controlRadius),
  );

  static final ThemeData dark = ThemeData(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: const TextTheme(
      titleMedium: TextStyle(fontWeight: FontWeight.w400),
      labelLarge: TextStyle(fontWeight: FontWeight.w400),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      space: 1,
      thickness: 1,
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      surface: AppColors.panel,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.mutedText,
      outline: AppColors.border,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: _controlShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: _controlShape,
        foregroundColor: AppColors.text,
        backgroundColor: AppColors.raised,
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.background,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
    ),
  );
}
