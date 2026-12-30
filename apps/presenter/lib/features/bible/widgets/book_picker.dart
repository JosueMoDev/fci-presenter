import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/passage_selection.dart';
import 'package:presenter/features/bible/widgets/book_list.dart';
import 'package:presenter/features/bible/widgets/book_picker_shortcuts.dart';
import 'package:presenter/features/bible/widgets/chapter_grid.dart';
import 'package:presenter/features/bible/widgets/passage_footer.dart';
import 'package:presenter/features/bible/widgets/passage_text.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

Future<void> showBookPicker(BuildContext context) {
  KeyboardState.focusedField?.focusNode.unfocus();
  return showDialog(context: context, builder: (_) => const _BookPicker());
}

Future<ProjectableContent?> showPassagePicker(
  BuildContext context, {
  required String confirmLabel,
}) => showDialog<ProjectableContent>(
  context: context,
  builder: (_) => TallControls(child: _BookPicker(passageLabel: confirmLabel)),
);

class _BookPicker extends ConsumerStatefulWidget {
  const new({this.passageLabel});

  final String? passageLabel;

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
  final _versesFocus = FocusNode();
  late int? _marked = _firstMarkOf(_initialBook);
  int? _verse;
  bool _isFiltered = false;
  String? _problem;
  PassageSelection? _passage;

  @override
  void dispose() {
    _text.dispose();
    _searchFocus.dispose();
    _versesFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    final passage = _passage;
    final passageLabel = widget.passageLabel;
    return BookPickerShortcuts(
      onWrite: _write,
      onMoveBook: _moveBook,
      onMoveChapter: _moveChapter,
      onOpen: _pressEnter,
      onMoveVerse: passage != null && _versesFocus.hasFocus ? _moveVerse : null,
      onConfirm: passage == null ? null : _confirm,
      child: FocusScope(
        autofocus: true,
        child: PickerDialog(
          title: passage?.chapter.title ?? book?.name ?? 'Libros',
          subtitle: switch (passage) {
            _ when passageLabel == null => null,
            null => 'Elige un capítulo.',
            _ => 'Arrastra para marcar varios. Doble clic para usarlos.',
          },
          leading: passage == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: Spacing.medium),
                  child: OutlinedButton.icon(
                    key: const ValueKey('passage-chapters'),
                    onPressed: _returnToChapters,
                    icon: const LineIcon(LineIcons.left, size: 18),
                    label: const Text('Capítulos'),
                  ),
                ),
          footer: passage == null || passageLabel == null
              ? null
              : PassageFooter(
                  selection: passage,
                  confirmLabel: passageLabel,
                  onConfirm: _confirm,
                ),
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
              : passage != null
              ? PassageText(
                  selection: passage,
                  focusNode: _versesFocus,
                  onChange: _choose,
                  onConfirm: _confirm,
                )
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

  void _pressEnter() {
    final passage = _passage;
    if (passage == null) {
      _openMarked();
    } else if (_versesFocus.hasPrimaryFocus) {
      _choose(passage.choosing(passage.markedVerse));
    }
  }

  void _choose(PassageSelection passage) {
    setState(() => _passage = passage);
    _versesFocus.requestFocus();
  }

  void _moveVerse(int step) =>
      setState(() => _passage = _passage?.movingMark(step.sign));

  void _returnToChapters() {
    setState(() => _passage = null);
    _searchFocus.requestFocus();
  }

  void _confirm() {
    final reference = _passage?.reference;
    if (reference != null) Navigator.of(context).pop(reference);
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
      _passage = null;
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
    _passage = null;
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
      _passage = null;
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
    if (widget.passageLabel != null) {
      unawaited(_showVerses(book, chapter, verse));
      return;
    }
    Navigator.of(context).pop();
    unawaited(
      ref.read(bibleProvider.notifier).openChapter(book, chapter, verse: verse),
    );
  }

  Future<void> _showVerses(BibleBook book, int number, int? verse) async {
    final version = ref.read(bibleProvider).version;
    if (version == null) return;
    final result = await ref
        .read(bibleSourceProvider)
        .chapter(version, book, number);
    if (!mounted || _book != book) return;
    setState(() {
      switch (result) {
        case Success(value: final chapter):
          final selection = PassageSelection(chapter);
          _marked = number;
          _problem = null;
          _passage = verse == null ? selection : selection.choosing(verse);
        case Failure(:final reason):
          _problem = bibleFailureText(reason);
      }
    });
    if (_passage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _versesFocus.requestFocus();
      });
    }
  }
}
