import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/reveal_range.dart';
import 'package:presenter/design_system/skipped_by_tab.dart';
import 'package:presenter/design_system/spacing.dart';

typedef _Row = ({double height, BibleBook? book, String label});

class BookList extends StatefulWidget {
  const new({
    required this.books,
    required this.selected,
    required this.isFiltered,
    required this.onSelect,
    super.key,
  });

  final List<BibleBook> books;
  final BibleBook? selected;
  final bool isFiltered;
  final ValueChanged<BibleBook> onSelect;

  @override
  State<BookList> createState() => _BookListState();
}

class _BookListState extends State<BookList> {
  static const double _bookHeight = 44;
  static const double _labelHeight = 32;

  final _scroll = ScrollController();
  late List<_Row> _rows = _rowsOf(widget);

  @override
  void initState() {
    super.initState();
    _revealSelected(rowsAround: 3);
  }

  @override
  void didUpdateWidget(BookList old) {
    super.didUpdateWidget(old);
    final hasNewBooks =
        old.books != widget.books || old.isFiltered != widget.isFiltered;
    if (hasNewBooks) _rows = _rowsOf(widget);
    if (hasNewBooks || old.selected != widget.selected) {
      _revealSelected(rowsAround: hasNewBooks ? 3 : 1);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<_Row> _rowsOf(BookList list) => [
    if (list.isFiltered)
      for (final book in list.books) _bookRow(book)
    else
      for (final (testament, label) in const [
        (Testament.old, 'Antiguo Testamento'),
        (Testament.newer, 'Nuevo Testamento'),
      ]) ...[
        (height: _labelHeight, book: null, label: label),
        for (final book in list.books)
          if (book.testament == testament) _bookRow(book),
      ],
  ];

  _Row _bookRow(BibleBook book) =>
      (height: _bookHeight, book: book, label: book.name);

  void _revealSelected({required int rowsAround}) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final index = _rows.indexWhere((row) => row.book == widget.selected);
        if (!mounted || index < 0) return;
        final top = _rows
            .take(index)
            .fold<double>(0, (total, row) => total + row.height);
        final space = rowsAround * _bookHeight;
        revealRange(_scroll, top - space, top + _bookHeight + space);
      });

  @override
  Widget build(BuildContext context) => ListView.builder(
    controller: _scroll,
    padding: const EdgeInsets.fromLTRB(
      Spacing.large,
      0,
      Spacing.large,
      Spacing.large,
    ),
    itemCount: _rows.length,
    itemExtentBuilder: (index, _) =>
        index < _rows.length ? _rows[index].height : null,
    itemBuilder: (context, index) {
      final (height: _, :book, :label) = _rows[index];
      return book == null
          ? Align(alignment: Alignment.centerLeft, child: Overline(label))
          : _tile(context, book);
    },
  );

  Widget _tile(BuildContext context, BibleBook book) => SkippedByTab(
    builder: (focusNode) => ListTile(
      focusNode: focusNode,
      key: ValueKey('book-${book.id}'),
      dense: true,
      selected: book == widget.selected,
      selectedColor: context.palette.onAccent,
      selectedTileColor: context.palette.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      title: Text(book.name, style: const TextStyle(fontSize: 15)),
      onTap: () => widget.onSelect(book),
    ),
  );
}
