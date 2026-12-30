import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/settings/widgets/setting_row.dart';

class ThemeOptions extends StatelessWidget {
  const new({required this.theme, required this.onChanged, super.key});

  static const Map<TextFamily, String> _families = {
    TextFamily.sans: 'Sencilla',
    TextFamily.serif: 'Con serifa',
  };
  static const Map<TextThickness, String> _thicknesses = {
    TextThickness.regular: 'Delgada',
    TextThickness.bold: 'Gruesa',
  };
  static const Map<TextScale, String> _scales = {
    TextScale.large: 'Grande',
    TextScale.medium: 'Mediano',
    TextScale.small: 'Pequeño',
  };
  static const Map<TextTone, String> _tones = {
    TextTone.white: 'Blanco',
    TextTone.cream: 'Crema',
    TextTone.yellow: 'Amarillo',
  };
  static const Map<TextPlacement, String> _placements = {
    TextPlacement.center: 'Centro',
    TextPlacement.left: 'Izquierda',
  };
  static const _shadows = {false: 'Sin sombra', true: 'Con sombra'};

  final ProjectionTheme theme;
  final ValueChanged<ProjectionTheme> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Spacing.medium * 2,
    runSpacing: Spacing.medium,
    children: [
      _row(
        'Letra',
        _families,
        theme.family,
        (family) => theme.copyWith(family: family),
      ),
      _row(
        'Grosor',
        _thicknesses,
        theme.thickness,
        (thickness) => theme.copyWith(thickness: thickness),
      ),
      _row(
        'Tamaño máximo',
        _scales,
        theme.scale,
        (scale) => theme.copyWith(scale: scale),
      ),
      _row(
        'Color del texto',
        _tones,
        theme.tone,
        (tone) => theme.copyWith(tone: tone),
      ),
      _row(
        'Alineación',
        _placements,
        theme.placement,
        (placement) => theme.copyWith(placement: placement),
      ),
      _row(
        'Sombra',
        _shadows,
        theme.hasShadow,
        (hasShadow) => theme.copyWith(hasShadow: hasShadow),
      ),
    ],
  );

  Widget _row<T>(
    String label,
    Map<T, String> options,
    T current,
    ProjectionTheme Function(T value) changed,
  ) => SettingRow(
    label: label,
    children: [
      for (final MapEntry(key: value, value: text) in options.entries)
        ChoiceButton(
          label: text,
          isSelected: value == current,
          onPressed: () => onChanged(changed(value)),
        ),
    ],
  );
}
