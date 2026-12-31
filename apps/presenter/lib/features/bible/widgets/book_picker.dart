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
import 'package:presenter/features/bible/bible_words.dart';
import 'package:presenter/features/bible/passage_selection.dart';
import 'package:presenter/features/bible/verse_finder.dart';
import 'package:presenter/features/bible/widgets/book_list.dart';
import 'package:presenter/features/bible/widgets/book_picker_shortcuts.dart';
import 'package:presenter/features/bible/widgets/chapter_grid.dart';
import 'package:presenter/features/bible/widgets/passage_footer.dart';
import 'package:presenter/features/bible/widgets/passage_matches.dart';
import 'package:presenter/features/bible/widgets/passage_text.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';
import 'package:presenter/features/bible/widgets/picker_side.dart';
import 'package:presenter/features/bible/widgets/version_choices.dart';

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
  late BibleVersion? _version = ref.read(bibleProvider).version;
  late List<BibleBook> _books = ref.read(bibleProvider).books;
  late final BibleChapter? _shown = ref.read(bibleProvider).chapter;
  late final _finder = VerseFinder(ref.read(bibleSourceProvider));
  late BibleBook? _book = _initialBook;
  late BookSearch _search = BookSearch(books: _books);
  final _text = TextEditingController();
  final _searchFocus = FocusNode();
  final _versesFocus = FocusNode();
  late int? _marked = _firstMarkOf(_book);
  int? _verse;
  bool _isFiltered = false;
  bool _isFindingVerses = false;
  int _lastOpening = 0;
  int _lastVersion = 0;
  String? _problem;
  PassageSelection? _passage;

  BibleBook? get _initialBook =>
      _bookWith(_shown?.book.id) ?? _books.firstOrNull;

  bool get _choosesPassage => widget.passageLabel != null;

  bool get _hasNoBook => _isFiltered && _search.books.isEmpty;

  bool get _listsEveryBook => _choosesPassage && _hasNoBook;

  bool get _hasMatches => _finder.matches.shown.isNotEmpty;

  bool get _showsMatches => _isFindingVerses && _passage == null && _hasMatches;

  bool get _isWaitingForMatches =>
      _isFindingVerses && _hasNoBook && _finder.isSearching;

  bool get _isUnknown =>
      _isFindingVerses && _hasNoBook && !_finder.isSearching && !_hasMatches;

  @override
  void initState() {
    super.initState();
    _finder.addListener(_refresh);
  }

  @override
  void dispose() {
    _finder.dispose();
    _text.dispose();
    _searchFocus.dispose();
    _versesFocus.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final passage = _passage;
    final passageLabel = widget.passageLabel;
    return BookPickerShortcuts(
      onWrite: _write,
      onMoveBook: _showsMatches && _hasNoBook ? _finder.moveMark : _moveBook,
      onMoveChapter: _moveChapter,
      onOpen: _pressEnter,
      onMoveVerse: passage != null && _versesFocus.hasFocus ? _moveVerse : null,
      onMoveMatch: _showsMatches ? _finder.moveMark : null,
      onConfirm: passage == null ? null : _confirm,
      child: FocusScope(
        autofocus: true,
        child: PickerDialog(
          title: _title,
          subtitle: _subtitle,
          leading: _leading,
          footer: passage == null || passageLabel == null
              ? null
              : PassageFooter(
                  selection: passage,
                  confirmLabel: passageLabel,
                  onConfirm: _confirm,
                ),
          side: PickerSide(
            text: _text,
            focusNode: _searchFocus,
            hint: _choosesPassage ? 'Juan 3 16 o palabras' : 'Buscar libro',
            shortcut: _choosesPassage ? null : '⌘ K',
            problem:
                _problem ??
                (_isUnknown ? 'No encuentro esa cita ni esas palabras.' : null),
            onWrite: _filter,
            onEnter: () => unawaited(_openMarked()),
            list: BookList(
              books: _listsEveryBook ? _books : _search.books,
              selected: _book,
              isFiltered: _isFiltered && !_listsEveryBook,
              onSelect: _select,
            ),
          ),
          child: _choosesPassage ? _withVersions(_content()) : _content(),
        ),
      ),
    );
  }

  String get _title => _showsMatches
      ? 'Resultados'
      : _passage?.chapter.title ?? _book?.name ?? 'Libros';

  String? get _subtitle {
    if (!_choosesPassage) return null;
    if (_showsMatches) return bibleMatchesLabel(_finder.matches);
    if (_passage != null) {
      return 'Arrastra para marcar varios. Doble clic para usarlos.';
    }
    return _book == null ? null : 'Elige un capítulo.';
  }

  Widget? get _leading {
    if (_hasMatches &&
        !_showsMatches &&
        (_isFindingVerses || _passage == null)) {
      return _backButton('passage-results', 'Resultados', _returnToMatches);
    }
    return _passage == null
        ? null
        : _backButton('passage-chapters', 'Capítulos', _returnToChapters);
  }

  Widget _backButton(String key, String label, VoidCallback onPressed) =>
      Padding(
        padding: const EdgeInsets.only(right: Spacing.medium),
        child: OutlinedButton.icon(
          key: ValueKey(key),
          onPressed: onPressed,
          icon: const LineIcon(LineIcons.left, size: 18),
          label: Text(label),
        ),
      );

  Widget _withVersions(Widget content) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      VersionChoices(
        versions: ref.read(bibleProvider).versions,
        current: _version,
        onChoose: (version) => unawaited(_useVersion(version)),
      ),
      Expanded(child: content),
    ],
  );

  Widget _content() {
    final book = _book;
    final passage = _passage;
    if (passage != null) {
      return PassageText(
        selection: passage,
        focusNode: _versesFocus,
        onChange: _choose,
        onConfirm: _confirm,
      );
    }
    if (_showsMatches) {
      return PassageMatches(
        matches: _finder.matches.shown,
        marked: _finder.marked,
        onOpen: (index) => unawaited(_openMatch(index)),
      );
    }
    if (_isWaitingForMatches) {
      return const Align(
        alignment: Alignment.topCenter,
        child: LinearProgressIndicator(),
      );
    }
    return book == null
        ? const SizedBox.shrink()
        : ChapterGrid(
            book: book,
            shownNumber: book.id == _shown?.book.id ? _shown?.number : null,
            markedNumber: _marked,
            onOpen: (number) => _open(book, number),
          );
  }

  void _pressEnter() {
    final passage = _passage;
    if (passage == null) {
      unawaited(_openMarked());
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

  void _returnToMatches() {
    setState(() {
      _lastOpening++;
      _passage = null;
      _problem = null;
      _isFindingVerses = true;
      _book = _search.books.firstOrNull;
    });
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
      _lastOpening++;
      _passage = null;
      _search = search;
      _isFindingVerses = _choosesPassage && isFiltered;
      _isFiltered = isFiltered;
      _book = book;
      _marked = search.numbers.isEmpty ? _firstMarkOf(book) : written?.chapter;
      _verse = written?.verse;
      _problem = search.books.isEmpty && !_choosesPassage
          ? 'No encuentro ese libro.'
          : null;
    });
    _findVerses();
  }

  void _findVerses() {
    final version = _version;
    final words = _choosesPassage ? bibleWordsOf(_text.text, _books) : null;
    if (version == null || words == null) {
      _finder.clear();
    } else {
      _finder.find(version, words, marksFirst: _hasNoBook);
    }
  }

  BibleBook? _bookWith(String? id) =>
      _books.where((book) => book.id == id).firstOrNull;

  int _firstMarkOf(BibleBook? book) {
    final shown = _shown;
    return shown != null && shown.book.id == book?.id ? shown.number : 1;
  }

  void _select(BibleBook book) => setState(() {
    _lastOpening++;
    _isFindingVerses = false;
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
      _lastOpening++;
      _isFindingVerses = false;
      _passage = null;
      _marked = next;
      _verse = null;
      _problem = null;
    });
  }

  Future<void> _openMarked() async {
    if (_isWaitingForMatches) await _finder.settled;
    if (!mounted) return;
    final match = _finder.marked;
    if (_isFindingVerses && match != null) {
      await _openMatch(match);
      return;
    }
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
    if (_choosesPassage) {
      unawaited(_openChapter(book, chapter, verse));
      return;
    }
    Navigator.of(context).pop();
    unawaited(
      ref.read(bibleProvider.notifier).openChapter(book, chapter, verse: verse),
    );
  }

  Future<void> _openChapter(BibleBook book, int number, int? verse) async {
    if (await _showVerses(book, number, verse)) {
      setState(() => _isFindingVerses = false);
    }
  }

  Future<void> _openMatch(int index) async {
    final match = _finder.matches.shown.elementAtOrNull(index);
    if (match == null) return;
    _finder.mark(index);
    await _showVerses(match.book, match.chapter, match.verse.verse);
  }

  Future<bool> _showVerses(BibleBook book, int number, int? verse) async {
    final version = _version;
    if (version == null) return false;
    _lastVersion++;
    final opening = ++_lastOpening;
    final result = await ref
        .read(bibleSourceProvider)
        .chapter(version, book, number);
    if (!mounted || opening != _lastOpening) return false;
    switch (result) {
      case Success(value: final chapter):
        final selection = PassageSelection(chapter);
        setState(() {
          _book = book;
          _marked = number;
          _problem = null;
          _passage = verse == null ? selection : selection.choosing(verse);
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _versesFocus.requestFocus();
        });
        return true;
      case Failure(:final reason):
        setState(() => _problem = bibleFailureText(reason));
        return false;
    }
  }

  Future<void> _useVersion(BibleVersion version) async {
    if (version == _version) return;
    final source = ref.read(bibleSourceProvider);
    final request = ++_lastVersion;
    final shown = _passage?.chapter;
    final books = await source.books(version);
    if (!mounted || request != _lastVersion) return;
    switch (books) {
      case Failure(:final reason):
        setState(() => _problem = bibleFailureText(reason));
      case Success(value: final books):
        final chapter = shown == null
            ? null
            : await _sameChapter(version, books, shown);
        if (!mounted || request != _lastVersion) return;
        switch (chapter) {
          case Failure(:final reason):
            setState(() => _problem = bibleFailureText(reason));
          case Success(value: final chapter):
            _applyVersion(version, books, chapter);
          case null:
            _applyVersion(version, books, null);
        }
    }
  }

  Future<Result<BibleChapter, BibleFailure>> _sameChapter(
    BibleVersion version,
    List<BibleBook> books,
    BibleChapter shown,
  ) async {
    final book = books.where((book) => book.id == shown.book.id).firstOrNull;
    return book == null
        ? const Failure(BibleFailure.unavailable)
        : await ref
              .read(bibleSourceProvider)
              .chapter(version, book, shown.number);
  }

  void _applyVersion(
    BibleVersion version,
    List<BibleBook> books,
    BibleChapter? chapter,
  ) {
    setState(() {
      _lastOpening++;
      _version = version;
      _books = books;
      _search = BookSearch.of(_text.text, books);
      _book = _bookWith(_book?.id);
      _passage = chapter == null ? null : _passage?.movedTo(chapter);
      _problem = null;
    });
    _findVerses();
  }
}
