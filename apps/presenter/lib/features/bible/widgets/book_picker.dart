import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/picker_dialog.dart';

Future<void> showBookPicker(BuildContext context) =>
    showDialog(context: context, builder: (_) => const _BookPicker());

class _BookPicker extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_BookPicker> createState() => _BookPickerState();
}

class _BookPickerState extends ConsumerState<_BookPicker> {
  static const double _rowHeight = 44;

  late final List<BibleBook> _books = ref.read(bibleProvider).books;
  late final BibleChapter? _shown = ref.read(bibleProvider).chapter;
  late BibleBook? _book =
      _books.where((book) => book.id == _shown?.book.id).firstOrNull ??
      _books.firstOrNull;
  late final _scroll = ScrollController(initialScrollOffset: _offsetOf(_book));

  double _offsetOf(BibleBook? book) {
    final index = book == null ? 0 : _books.indexOf(book);
    return index > 3 ? (index - 3) * _rowHeight : 0;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    return PickerDialog(
      title: book?.name ?? 'Libros',
      side: ListView(
        controller: _scroll,
        padding: const EdgeInsets.all(Spacing.small),
        children: [
          for (final (testament, label) in const [
            (Testament.old, 'Antiguo Testamento'),
            (Testament.newer, 'Nuevo Testamento'),
          ]) ...[
            Padding(
              padding: const EdgeInsets.all(Spacing.small),
              child: Overline(label),
            ),
            for (final item in _books)
              if (item.testament == testament)
                SizedBox(height: _rowHeight, child: _bookTile(item)),
          ],
        ],
      ),
      child: book == null
          ? const SizedBox.shrink()
          : GridView.extent(
              maxCrossAxisExtent: 84,
              mainAxisSpacing: Spacing.small,
              crossAxisSpacing: Spacing.small,
              childAspectRatio: 1.3,
              children: [
                for (var number = 1; number <= book.chapterCount; number++)
                  _chapterButton(book, number),
              ],
            ),
    );
  }

  Widget _bookTile(BibleBook book) {
    final isSelected = book == _book;
    return ListTile(
      key: ValueKey('book-${book.id}'),
      dense: true,
      selected: isSelected,
      selectedColor: context.palette.onAccent,
      selectedTileColor: context.palette.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      title: Text(book.name, style: const TextStyle(fontSize: 15)),
      onTap: () => setState(() => _book = book),
    );
  }

  Widget _chapterButton(BibleBook book, int number) {
    final isShown = book.id == _shown?.book.id && number == _shown?.number;
    return Material(
      color: isShown ? context.palette.accent : context.palette.raised,
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      child: InkWell(
        key: ValueKey('chapter-$number'),
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        onTap: () {
          Navigator.of(context).pop();
          unawaited(ref.read(bibleProvider.notifier).openChapter(book, number));
        },
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isShown ? context.palette.onAccent : context.palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
