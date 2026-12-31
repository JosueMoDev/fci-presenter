import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const new({
    required this.background,
    required this.panel,
    required this.raised,
    required this.border,
    required this.fieldBorder,
    required this.text,
    required this.mutedText,
    required this.accent,
    required this.onAccent,
    required this.accentSurface,
    required this.positive,
    required this.danger,
    required this.focus,
  });

  static const dark = AppPalette(
    background: AppColors.background,
    panel: AppColors.panel,
    raised: AppColors.raised,
    border: AppColors.border,
    fieldBorder: AppColors.mutedText,
    text: AppColors.text,
    mutedText: AppColors.mutedText,
    accent: AppColors.accent,
    onAccent: AppColors.onAccent,
    accentSurface: AppColors.accentSurface,
    positive: AppColors.positive,
    danger: AppColors.danger,
    focus: AppColors.focus,
  );

  static const light = AppPalette(
    background: Color(0xFFF3EFE9),
    panel: Color(0xFFFDFBF8),
    raised: Color(0xFFECE6DD),
    border: Color(0xFFDDD5C9),
    fieldBorder: Color(0xFF8A8073),
    text: Color(0xFF26221E),
    mutedText: Color(0xFF615A51),
    accent: Color(0xFF6B46C1),
    onAccent: Color(0xFFFFFFFF),
    accentSurface: Color(0xFFEAE2F7),
    positive: Color(0xFF1F6B4A),
    danger: Color(0xFFC62828),
    focus: Color(0xFFB45309),
  );

  final Color background;
  final Color panel;
  final Color raised;
  final Color border;
  final Color fieldBorder;
  final Color text;
  final Color mutedText;
  final Color accent;
  final Color onAccent;
  final Color accentSurface;
  final Color positive;
  final Color danger;
  final Color focus;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension PaletteOfContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
