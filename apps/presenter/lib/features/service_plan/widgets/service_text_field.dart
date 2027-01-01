import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';

class ServiceTextField extends StatefulWidget {
  const new({
    required this.label,
    required this.text,
    required this.onChanged,
    required this.fieldKey,
    this.lines = 1,
    this.focusNode,
    this.hint,
    this.prefix,
    this.prefixWidth = 0,
    this.onSubmitted,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final String text;
  final ValueChanged<String> onChanged;
  final Key fieldKey;
  final int lines;
  final FocusNode? focusNode;
  final String? hint;
  final Widget? prefix;
  final double prefixWidth;
  final VoidCallback? onSubmitted;
  final bool autofocus;

  @override
  State<ServiceTextField> createState() => _ServiceTextFieldState();
}

class _ServiceTextFieldState extends State<ServiceTextField> {
  late final _controller = TextEditingController(text: widget.text);
  final _ownFocus = FocusNode();

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  @override
  void initState() {
    super.initState();
    if (!widget.autofocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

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
    _ownFocus.dispose();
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
          focusNode: _focus,
          onChanged: widget.onChanged,
          onSubmitted: (_) => widget.onSubmitted?.call(),
          style: TallControls.fieldStyle,
          decoration: InputDecoration(
            fillColor: context.palette.raised,
            hintText: widget.hint,
            prefixIcon: widget.prefix,
            prefixIconConstraints: BoxConstraints.tightFor(
              width: widget.prefixWidth,
              height: Spacing.tallControlHeight,
            ),
          ),
          minLines: widget.lines,
          maxLines: widget.lines,
        ),
      ),
    ],
  );
}
