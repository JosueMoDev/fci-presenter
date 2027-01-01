import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class PickerSide extends StatelessWidget {
  const new({
    required this.text,
    required this.focusNode,
    required this.hint,
    required this.problem,
    required this.onWrite,
    required this.onEnter,
    required this.list,
    this.shortcut,
    super.key,
  });

  final TextEditingController text;
  final FocusNode focusNode;
  final String hint;
  final String? problem;
  final ValueChanged<String> onWrite;
  final VoidCallback onEnter;
  final Widget list;
  final String? shortcut;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.large,
          Spacing.large,
          Spacing.large,
          Spacing.medium,
        ),
        child: TextField(
          key: const ValueKey('book-search'),
          controller: text,
          focusNode: focusNode,
          autofocus: true,
          onChanged: onWrite,
          onEditingComplete: onEnter,
          decoration: InputDecoration(
            prefixIcon: const LineIcon(LineIcons.search, size: 20),
            hintText: hint,
            suffixText: shortcut,
            errorText: problem,
            errorMaxLines: 2,
          ),
        ),
      ),
      Expanded(child: list),
    ],
  );
}
