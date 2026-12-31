import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/tall_controls.dart';

class ServiceTextField extends StatefulWidget {
  const new({
    required this.label,
    required this.text,
    required this.onChanged,
    required this.fieldKey,
    this.lines = 1,
    this.focusNode,
    super.key,
  });

  final String label;
  final String text;
  final ValueChanged<String> onChanged;
  final Key fieldKey;
  final int lines;
  final FocusNode? focusNode;

  @override
  State<ServiceTextField> createState() => _ServiceTextFieldState();
}

class _ServiceTextFieldState extends State<ServiceTextField> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void didUpdateWidget(ServiceTextField old) {
    super.didUpdateWidget(old);
    if (widget.text != old.text && widget.text != _controller.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      ExcludeSemantics(
        child: Text(
          widget.label,
          style: TextStyle(fontSize: 13, color: context.palette.mutedText),
        ),
      ),
      Semantics(
        label: widget.label,
        child: TextField(
          key: widget.fieldKey,
          controller: _controller,
          focusNode: widget.focusNode,
          onChanged: widget.onChanged,
          style: TallControls.fieldStyle,
          decoration: InputDecoration(fillColor: context.palette.raised),
          minLines: widget.lines,
          maxLines: widget.lines,
        ),
      ),
    ],
  );
}
