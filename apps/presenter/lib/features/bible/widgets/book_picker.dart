import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/book_list.dart';
import 'package:presenter/features/bible/widgets/book_picker_shortcuts.dart';
import 'package:presenter/features/bible/widgets/chapter_grid.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

Future<void> showBookPicker(BuildContext context) {
  KeyboardState.focusedField?.focusNode.unfocus();
  return showDialog(context: context, builder: (_) => const _BookPicker());
}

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
  final _text = TextEditingController();
  final _searchFocus = FocusNode();
  late int? _marked = _firstMarkOf(_initialBook);
  int? _verse;
  bool _isFiltered = false;
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    return BookPickerShortcuts(
      onWrite: _write,
      onMoveBook: _moveBook,
      onMoveChapter: _moveChapter,
      onOpen: _openMarked,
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
                  onEditingComplete: _openMarked,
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
                  markedNumber: _marked,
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
    final written = book == null || search.numbers.isEmpty
        ? null
        : search.referenceTo(book);
    setState(() {
      _search = search;
      _isFiltered = isFiltered;
      _book = book;
      _marked = search.numbers.isEmpty ? _firstMarkOf(book) : written?.chapter;
      _verse = written?.verse;
      _problem = search.books.isEmpty ? 'No encuentro ese libro.' : null;
    });
  }

  int _firstMarkOf(BibleBook? book) {
    final shown = _shown;
    return shown != null && shown.book.id == book?.id ? shown.number : 1;
  }

  void _select(BibleBook book) => setState(() {
    _book = book;
    _marked = _firstMarkOf(book);
    _verse = null;
    _problem = null;
  });

  void _moveBook(int step) {
    final book = _book;
    if (book == null) return;
    final next = _search.books.indexOf(book) + step;
    if (next < 0 || next >= _search.books.length) return;
    _select(_search.books[next]);
  }

  void _moveChapter(int step) {
    final book = _book;
    if (book == null) return;
    final marked = _marked;
    final next = marked == null ? 1 : marked + step;
    if (next < 1 || next > book.chapterCount) return;
    setState(() {
      _marked = next;
      _verse = null;
      _problem = null;
    });
  }

  void _openMarked() {
    final book = _book;
    if (book == null) return;
    final marked = _marked;
    if (marked != null) {
      _open(book, marked, verse: _verse);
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
}
