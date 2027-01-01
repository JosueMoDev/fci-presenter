import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_section.dart';

class LibrarySearchField extends ConsumerStatefulWidget {
  const new({
    required this.section,
    required this.hint,
    required this.focusNode,
    super.key,
  });

  final LibrarySection section;
  final String hint;
  final FocusNode focusNode;

  @override
  ConsumerState<LibrarySearchField> createState() => _LibrarySearchFieldState();
}

class _LibrarySearchFieldState extends ConsumerState<LibrarySearchField> {
  late final _controller = TextEditingController(
    text: ref.read(libraryQueryProvider(widget.section)),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): _leave},
    child: TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      onChanged: _search,
      onTapOutside: (_) => widget.focusNode.unfocus(),
      decoration: InputDecoration(
        prefixIcon: const LineIcon(LineIcons.search, size: 20),
        hintText: widget.hint,
        suffixText: '⌘ K',
      ),
    ),
  );

  void _search(String query) =>
      ref.read(libraryQueryProvider(widget.section).notifier).search(query);

  void _leave() {
    _controller.clear();
    _search('');
    widget.focusNode.unfocus();
  }
}
