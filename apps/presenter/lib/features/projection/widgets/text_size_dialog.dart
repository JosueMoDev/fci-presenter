import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/widgets/output_sample.dart';
import 'package:presenter/features/projection/widgets/output_slider_dialog.dart';

Future<OutputTextSize?> askTextSize(
  BuildContext context, {
  required Output output,
  required OutputTextSize current,
}) async {
  final index = await showDialog<int>(
    context: context,
    builder: (_) => TextSizeDialog(output: output, current: current),
  );
  return index == null ? null : OutputTextSize.values[index];
}

class TextSizeDialog extends StatelessWidget {
  const new({required this.output, required this.current, super.key});

  final Output output;
  final OutputTextSize current;

  @override
  Widget build(BuildContext context) => OutputSliderDialog(
    icon: LineIcons.textSize,
    title: 'Tamaño del texto',
    output: output,
    percents: [for (final size in OutputTextSize.values) size.percent],
    current: current.index,
    initial: OutputTextSize.normal.index,
    sampleOf: (index) =>
        OutputSample(output: output, textSize: OutputTextSize.values[index]),
    lowEnd: _letters(15, context.palette.mutedText),
    highEnd: _letters(32, context.palette.text),
  );

  Widget _letters(double fontSize, Color color) => Text(
    'Aa',
    style: TextStyle(
      color: color,
      fontSize: fontSize,
      height: 1,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
  );
}
