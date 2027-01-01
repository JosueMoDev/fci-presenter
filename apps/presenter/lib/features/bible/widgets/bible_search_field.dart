import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/bible/bible_matches_provider.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';

class BibleSearchField extends ConsumerStatefulWidget {
  const new({required this.focusNode, super.key});

  final FocusNode focusNode;

  @override
  ConsumerState<BibleSearchField> createState() => _BibleSearchFieldState();
}

class _BibleSearchFieldState extends ConsumerState<BibleSearchField> {
  late final _controller = TextEditingController(
    text: ref.read(libraryQueryProvider(LibrarySection.bible)),
  );
  bool _isUnknown = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.escape): _leave},
    child: TextField(
      key: const ValueKey('bible-search'),
      controller: _controller,
      focusNode: widget.focusNode,
      onChanged: _search,
      onEditingComplete: _open,
      onTapOutside: (_) => widget.focusNode.unfocus(),
      decoration: InputDecoration(
        prefixIcon: const LineIcon(LineIcons.search, size: 20),
        hintText: 'Juan 3 16 o palabras',
        suffixText: '⌘ K',
        errorText: _isUnknown
            ? 'No encuentro esa cita ni esas palabras.'
            : null,
      ),
    ),
  );

  Future<void> _open() async {
    final reference = BibleReference.parse(
      _controller.text,
      ref.read(bibleProvider).books,
    );
    if (reference == null) {
      await _openFirstMatch();
      return;
    }
    _leave();
    unawaited(
      ref
          .read(bibleProvider.notifier)
          .openChapter(
            reference.book,
            reference.chapter,
            verse: reference.verse,
          ),
    );
  }

  Future<void> _openFirstMatch() async {
    final matches = await ref.read(bibleMatchesProvider.future);
    if (!mounted) return;
    final first = matches?.shown.firstOrNull;
    if (first == null) {
      setState(() => _isUnknown = true);
      return;
    }
    widget.focusNode.unfocus();
    await ref.read(bibleProvider.notifier).openMatch(first);
  }

  void _search(String query) {
    setState(() => _isUnknown = false);
    ref.read(libraryQueryProvider(LibrarySection.bible).notifier).search(query);
    ref.read(bibleWordsProvider) == null
        ? ref.read(bibleProvider.notifier).showChapter()
        : ref.read(openContentProvider.notifier).close();
  }

  void _leave() {
    _controller.clear();
    _search('');
    widget.focusNode.unfocus();
  }
}
