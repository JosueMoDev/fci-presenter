import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/stepped_slider.dart';

class OutputSliderDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.output,
    required this.percents,
    required this.current,
    required this.initial,
    required this.sampleOf,
    required this.lowEnd,
    required this.highEnd,
    this.noteOf,
    super.key,
  });

  final String title;
  final Output output;
  final List<int> percents;
  final int current;
  final int initial;
  final Widget Function(int index) sampleOf;
  final Widget lowEnd;
  final Widget highEnd;
  final String? Function(int index)? noteOf;

  @override
  State<OutputSliderDialog> createState() => _OutputSliderDialogState();
}

class _OutputSliderDialogState extends State<OutputSliderDialog> {
  static const double _width = 560;
  static const double _exampleGap = 18;
  static const double _radius = 20;
  static const double _footerPadding = 15;
  static const double _sliderGap = Spacing.large - Spacing.medium;
  static const double _noteHeight = 20;

  late int _chosen = widget.current;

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
                  widget.sampleOf(_chosen),
                  Padding(
                    padding: const EdgeInsets.only(top: _sliderGap),
                    child: _slider(),
                  ),
                  if (widget.noteOf case final noteOf?)
                    _note(context, noteOf(_chosen)),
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
      Text(
        widget.title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      Text(
        widget.output.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: context.palette.mutedText, fontSize: 14),
      ),
    ],
  );

  Widget _slider() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _exampleGap,
    children: [
      _end(widget.lowEnd),
      Expanded(
        child: SteppedSlider(
          autofocus: true,
          count: widget.percents.length,
          index: _chosen,
          initialIndex: widget.initial,
          labelOf: (index) => '${widget.percents[index]} %',
          onChanged: _choose,
        ),
      ),
      _end(widget.highEnd),
    ],
  );

  Widget _end(Widget example) => ExcludeSemantics(
    child: SizedBox(
      height: SteppedSlider.height,
      child: Center(widthFactor: 1, child: example),
    ),
  );

  Widget _note(BuildContext context, String? note) => SizedBox(
    height: _noteHeight,
    child: note == null
        ? null
        : Text(
            note,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.palette.mutedText, fontSize: 13),
          ),
  );

  void _choose(int index) => setState(() => _chosen = index);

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
          onPressed: () => _choose(widget.initial),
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
