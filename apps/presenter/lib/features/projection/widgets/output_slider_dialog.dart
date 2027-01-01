import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/question_dialog.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/stepped_slider.dart';

class OutputSliderDialog extends StatefulWidget {
  const new({
    required this.icon,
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

  final LineIcons icon;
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
  static const double _noteHeight = 20;

  late int _chosen = widget.current;

  @override
  Widget build(BuildContext context) => QuestionDialog(
    icon: widget.icon,
    title: widget.title,
    detail: widget.output.name,
    width: _width,
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        widget.sampleOf(_chosen),
        _slider(),
        if (widget.noteOf case final noteOf?) _note(context, noteOf(_chosen)),
      ],
    ),
    sideAction: TextButton(
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: () => _choose(widget.initial),
      child: const Text('Restablecer'),
    ),
    actions: [
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_chosen),
        child: const Text('Guardar'),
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
}
