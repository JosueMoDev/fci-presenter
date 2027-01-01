import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';

class EntryForm extends StatefulWidget {
  const new({
    required this.fieldKey,
    required this.buttonKey,
    required this.hint,
    required this.onAdd,
    super.key,
  });

  final Key fieldKey;
  final Key buttonKey;
  final String hint;
  final String? Function(String written) onAdd;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  static const _maxLines = 4;

  final _text = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Spacing.small,
    children: [
      Expanded(
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.enter): _add,
            const SingleActivator(LogicalKeyboardKey.numpadEnter): _add,
          },
          child: TextField(
            key: widget.fieldKey,
            controller: _text,
            style: TallControls.fieldStyle,
            minLines: 1,
            maxLines: _maxLines,
            textInputAction: TextInputAction.done,
            onChanged: _follow,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              fillColor: context.palette.raised,
              hintText: widget.hint,
              errorText: _problem,
            ),
          ),
        ),
      ),
      OutlinedButton(
        key: widget.buttonKey,
        onPressed: _add,
        child: const Text('Agregar'),
      ),
    ],
  );

  void _follow(String written) {
    if (written.contains(RegExp(r'[\r\n]'))) return _add();
    if (_problem != null) setState(() => _problem = null);
  }

  void _add() {
    final written = _text.text;
    _text.clear();
    if (written.trim().isEmpty) return;
    final problem = widget.onAdd(written);
    setState(() => _problem = problem);
  }
}
