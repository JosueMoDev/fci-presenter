import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/settings/widgets/letter_sample.dart';
import 'package:presenter/features/settings/widgets/setting_row.dart';
import 'package:presenter/features/settings/widgets/theme_sample.dart';
import 'package:presenter/features/settings/widgets/tone_sample.dart';
import 'package:presenter/features/settings/widgets/two_columns.dart';

class ThemeOptions extends StatelessWidget {
  const new({required this.theme, required this.onChanged, super.key});

  static const double _tallButton = 49;
  static const double _iconSize = 16;
  static const double _letterSize = 16;
  static const double _maxStackedSampleWidth = 420;

  static const Map<TextFamily, String> _families = {
    TextFamily.sans: 'Sencilla',
    TextFamily.serif: 'Con serifa',
  };
  static const Map<TextThickness, String> _thicknesses = {
    TextThickness.regular: 'Delgada',
    TextThickness.bold: 'Gruesa',
  };
  static const Map<TextScale, (String, double)> _scales = {
    TextScale.large: ('Grande', 20),
    TextScale.medium: ('Mediano', 16),
    TextScale.small: ('Pequeño', 12),
  };
  static const Map<TextTone, String> _tones = {
    TextTone.white: 'Blanco',
    TextTone.cream: 'Crema',
    TextTone.lilac: 'Lila',
  };
  static const Map<TextPlacement, (String, LineIcons)> _placements = {
    TextPlacement.center: ('Centro', LineIcons.alignCenter),
    TextPlacement.justified: ('Justificado', LineIcons.alignJustify),
  };
  static const _shadows = {false: 'Sin sombra', true: 'Con sombra'};

  final ProjectionTheme theme;
  final ValueChanged<ProjectionTheme> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: TwoColumns.rowGap,
    children: [
      LayoutBuilder(
        builder: (context, constraints) => TwoColumns.fitIn(context)
            ? _besideSample((constraints.maxWidth - TwoColumns.gap) / 2)
            : _belowSample(),
      ),
      TwoColumns(left: _scale(), right: _tone()),
      TwoColumns(left: _placement(), right: _shadow()),
    ],
  );

  Widget _besideSample(double columnWidth) => TwoColumns(
    left: ThemeSample(theme: theme),
    right: ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: columnWidth / ThemeSample.aspectRatio,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [_family(), _thickness()],
      ),
    ),
  );

  Widget _belowSample() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: TwoColumns.rowGap,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxStackedSampleWidth),
        child: ThemeSample(theme: theme),
      ),
      _family(),
      _thickness(),
    ],
  );

  Widget _family() => SettingRow(
    label: 'Letra',
    children: [
      for (final MapEntry(key: family, value: label) in _families.entries)
        ChoiceButton(
          label: label,
          height: _tallButton,
          sample: LetterSample(
            'Aa',
            fontSize: _letterSize,
            theme: ProjectionTheme(family: family),
          ),
          isSelected: family == theme.family,
          onPressed: () => onChanged(theme.copyWith(family: family)),
        ),
    ],
  );

  Widget _thickness() => SettingRow(
    label: 'Grosor',
    children: [
      for (final MapEntry(key: thickness, value: label) in _thicknesses.entries)
        ChoiceButton(
          label: label,
          height: _tallButton,
          sample: LetterSample(
            'Aa',
            fontSize: _letterSize,
            theme: ProjectionTheme(thickness: thickness),
          ),
          isSelected: thickness == theme.thickness,
          onPressed: () => onChanged(theme.copyWith(thickness: thickness)),
        ),
    ],
  );

  Widget _scale() => SettingRow(
    label: 'Tamaño máximo',
    children: [
      for (final MapEntry(key: scale, value: (label, size)) in _scales.entries)
        ChoiceButton(
          label: label,
          sample: LetterSample(
            'A',
            fontSize: size,
            theme: const ProjectionTheme(thickness: TextThickness.bold),
          ),
          isSelected: scale == theme.scale,
          onPressed: () => onChanged(theme.copyWith(scale: scale)),
        ),
    ],
  );

  Widget _tone() => SettingRow(
    label: 'Color del texto',
    children: [
      for (final MapEntry(key: tone, value: label) in _tones.entries)
        ChoiceButton(
          label: label,
          sample: ToneSample(tone),
          isSelected: tone == theme.tone,
          onPressed: () => onChanged(theme.copyWith(tone: tone)),
        ),
    ],
  );

  Widget _placement() => SettingRow(
    label: 'Alineación',
    children: [
      for (final MapEntry(key: placement, value: (label, icon))
          in _placements.entries)
        ChoiceButton(
          label: label,
          sample: LineIcon(icon, size: _iconSize),
          isSelected: placement == theme.placement,
          onPressed: () => onChanged(theme.copyWith(placement: placement)),
        ),
    ],
  );

  Widget _shadow() => SettingRow(
    label: 'Sombra',
    children: [
      for (final MapEntry(key: hasShadow, value: label) in _shadows.entries)
        ChoiceButton(
          label: label,
          sample: LetterSample(
            'A',
            fontSize: _letterSize,
            theme: ProjectionTheme(
              thickness: TextThickness.bold,
              hasShadow: hasShadow,
            ),
          ),
          isSelected: hasShadow == theme.hasShadow,
          onPressed: () => onChanged(theme.copyWith(hasShadow: hasShadow)),
        ),
    ],
  );
}
