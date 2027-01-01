import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/widgets/service_text_field.dart';

class VisitorNames extends StatefulWidget {
  const new({
    required this.names,
    required this.onChange,
    required this.onRemove,
    super.key,
  });

  final List<String> names;
  final void Function(int index, String name) onChange;
  final ValueChanged<int> onRemove;

  @override
  State<VisitorNames> createState() => _VisitorNamesState();
}

class _VisitorNamesState extends State<VisitorNames> {
  String? _edited;
  String _written = '';

  @override
  Widget build(BuildContext context) {
    final edited = _edited;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        if (edited != null && widget.names.contains(edited))
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: Spacing.small,
            children: [
              Expanded(
                child: ServiceTextField(
                  key: ValueKey('edit-$edited'),
                  label: 'Corregir el texto',
                  fieldKey: const ValueKey('visitor-edit'),
                  text: edited,
                  autofocus: true,
                  onChanged: (written) => _written = written,
                  onSubmitted: _finish,
                ),
              ),
              OutlinedButton(
                key: const ValueKey('visitor-edit-done'),
                onPressed: _finish,
                child: const Text('Listo'),
              ),
            ],
          ),
        Wrap(
          spacing: Spacing.small,
          runSpacing: Spacing.small,
          children: [
            for (final (index, name) in widget.names.indexed)
              _chip(context, index, name),
          ],
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, int index, String name) => DecoratedBox(
    key: ValueKey('visitor-$index'),
    decoration: BoxDecoration(
      color: context.palette.raised,
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      border: Border.all(color: context.palette.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Tooltip(
            message: 'Corregir',
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: context.palette.text,
              ),
              onPressed: () => setState(() {
                _edited = name;
                _written = name;
              }),
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Quitar a $name',
          onPressed: () => widget.onRemove(index),
          icon: const LineIcon(LineIcons.close, size: 16),
        ),
      ],
    ),
  );

  void _finish() {
    final index = widget.names.indexWhere((name) => name == _edited);
    if (index >= 0) widget.onChange(index, _written);
    setState(() => _edited = null);
  }
}
