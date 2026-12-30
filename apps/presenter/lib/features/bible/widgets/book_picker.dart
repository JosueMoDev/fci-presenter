import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/book_list.dart';
import 'package:presenter/features/bible/widgets/chapter_grid.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

Future<void> showBookPicker(BuildContext context) =>
    showDialog(context: context, builder: (_) => const _BookPicker());

class _BookPicker extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_BookPicker> createState() => _BookPickerState();
}

class _BookPickerState extends ConsumerState<_BookPicker> {
  late final List<BibleBook> _books = ref.read(bibleProvider).books;
  late final BibleChapter? _shown = ref.read(bibleProvider).chapter;
  late final BibleBook? _initialBook =
      _books.where((book) => book.id == _shown?.book.id).firstOrNull ??
      _books.firstOrNull;
  late BibleBook? _book = _initialBook;
  late BookSearch _search = BookSearch(books: _books);
  late final _scroll = ScrollController(
    initialScrollOffset: _offsetOf(_initialBook),
  );
  final _text = TextEditingController();
  final _searchFocus = FocusNode();
  bool _isFiltered = false;
  String? _problem;

  double _offsetOf(BibleBook? book) {
    final index = book == null ? 0 : _books.indexOf(book);
    return index > 3 ? (index - 3) * BookList.rowHeight : 0;
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _write,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _write,
      },
      child: FocusScope(
        autofocus: true,
        child: PickerDialog(
          title: book?.name ?? 'Libros',
          side: Column(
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
                  controller: _text,
                  focusNode: _searchFocus,
                  autofocus: true,
                  onChanged: _filter,
                  onEditingComplete: _openSearched,
                  decoration: InputDecoration(
                    prefixIcon: const LineIcon(LineIcons.search, size: 20),
                    hintText: 'Buscar libro',
                    suffixText: '⌘ K',
                    errorText: _problem,
                    errorMaxLines: 2,
                  ),
                ),
              ),
              Expanded(
                child: BookList(
                  books: _search.books,
                  selected: book,
                  isFiltered: _isFiltered,
                  controller: _scroll,
                  onSelect: _select,
                ),
              ),
            ],
          ),
          child: book == null
              ? const SizedBox.shrink()
              : ChapterGrid(
                  book: book,
                  shownNumber: book.id == _shown?.book.id
                      ? _shown?.number
                      : null,
                  onOpen: (number) => _open(book, number),
                ),
        ),
      ),
    );
  }

  void _write() {
    _searchFocus.requestFocus();
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
  }

  void _filter(String text) {
    final search = BookSearch.of(text, _books);
    final isFiltered = text.trim().isNotEmpty;
    final book = isFiltered ? search.books.firstOrNull : _initialBook;
    setState(() {
      _search = search;
      _isFiltered = isFiltered;
      _book = book;
      _problem = search.books.isEmpty ? 'No encuentro ese libro.' : null;
    });
    _scrollTo(isFiltered ? 0 : _offsetOf(book));
  }

  void _select(BibleBook book) => setState(() {
    _book = book;
    _problem = null;
  });

  void _openSearched() {
    final book = _book;
    if (book == null) return;
    final reference = _search.referenceTo(book);
    if (reference != null) {
      _open(book, reference.chapter, verse: reference.verse);
      return;
    }
    setState(
      () => _problem = book.chapterCount == 1
          ? '${book.name} tiene 1 capítulo.'
          : '${book.name} tiene ${book.chapterCount} capítulos.',
    );
  }

  void _open(BibleBook book, int chapter, {int? verse}) {
    Navigator.of(context).pop();
    unawaited(
      ref.read(bibleProvider.notifier).openChapter(book, chapter, verse: verse),
    );
  }

  void _scrollTo(double offset) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scroll.hasClients) return;
        _scroll.jumpTo(min(offset, _scroll.position.maxScrollExtent));
      });
}
