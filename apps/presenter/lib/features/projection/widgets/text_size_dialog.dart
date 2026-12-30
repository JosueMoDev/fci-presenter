import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/stepped_slider.dart';
import 'package:presenter/features/projection/widgets/text_size_sample.dart';

Future<OutputTextSize?> askTextSize(
  BuildContext context, {
  required Output output,
  required OutputTextSize current,
}) => showDialog<OutputTextSize>(
  context: context,
  builder: (_) => TextSizeDialog(output: output, current: current),
);

class TextSizeDialog extends StatefulWidget {
  const new({required this.output, required this.current, super.key});

  final Output output;
  final OutputTextSize current;

  @override
  State<TextSizeDialog> createState() => _TextSizeDialogState();
}

class _TextSizeDialogState extends State<TextSizeDialog> {
  static const double _width = 560;
  static const double _exampleGap = 18;
  static const double _radius = 20;
  static const double _footerPadding = 15;
  static const double _sliderGap = Spacing.large - Spacing.medium;

  late OutputTextSize _chosen = widget.current;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.palette.panel,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(_radius),
    ),
    child: SizedBox(
      width: _width,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(Spacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Spacing.medium,
                children: [
                  _header(context),
                  TextSizeSample(output: widget.output, size: _chosen),
                  Padding(
                    padding: const EdgeInsets.only(top: _sliderGap),
                    child: _slider(context),
                  ),
                ],
              ),
            ),
            const Divider(),
            _footer(context),
          ],
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Tamaño del texto',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      Text(
        widget.output.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: context.palette.mutedText, fontSize: 14),
      ),
    ],
  );

  Widget _slider(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _exampleGap,
    children: [
      _letters(15, context.palette.mutedText),
      Expanded(
        child: SteppedSlider(
          autofocus: true,
          count: OutputTextSize.values.length,
          index: _chosen.index,
          initialIndex: OutputTextSize.normal.index,
          labelOf: (index) => '${OutputTextSize.values[index].percent} %',
          onChanged: (index) => _choose(OutputTextSize.values[index]),
        ),
      ),
      _letters(32, context.palette.text),
    ],
  );

  Widget _letters(double fontSize, Color color) => ExcludeSemantics(
    child: SizedBox(
      height: SteppedSlider.height,
      child: Center(
        widthFactor: 1,
        child: Text(
          'Aa',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            height: 1,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
      ),
    ),
  );

  void _choose(OutputTextSize size) => setState(() => _chosen = size);

  Widget _footer(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.large,
      vertical: _footerPadding,
    ),
    child: Row(
      spacing: Spacing.small,
      children: [
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: context.palette.accent,
          ),
          onPressed: () => _choose(OutputTextSize.normal),
          child: const Text('Restablecer'),
        ),
        const Spacer(),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_chosen),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
}
