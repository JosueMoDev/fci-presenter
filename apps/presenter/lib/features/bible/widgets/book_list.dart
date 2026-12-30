import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';

class BookList extends StatelessWidget {
  const new({
    required this.books,
    required this.selected,
    required this.isFiltered,
    required this.controller,
    required this.onSelect,
    super.key,
  });

  static const double rowHeight = 44;

  final List<BibleBook> books;
  final BibleBook? selected;
  final bool isFiltered;
  final ScrollController controller;
  final ValueChanged<BibleBook> onSelect;

  @override
  Widget build(BuildContext context) => ListView(
    controller: controller,
    padding: const EdgeInsets.fromLTRB(
      Spacing.large,
      0,
      Spacing.large,
      Spacing.large,
    ),
    children: isFiltered
        ? [for (final book in books) _tile(context, book)]
        : [
            ..._testament(context, Testament.old, 'Antiguo Testamento'),
            ..._testament(context, Testament.newer, 'Nuevo Testamento'),
          ],
  );

  List<Widget> _testament(
    BuildContext context,
    Testament testament,
    String label,
  ) => [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.small),
      child: Overline(label),
    ),
    for (final book in books)
      if (book.testament == testament) _tile(context, book),
  ];

  Widget _tile(BuildContext context, BibleBook book) => SizedBox(
    height: rowHeight,
    child: ListTile(
      key: ValueKey('book-${book.id}'),
      dense: true,
      selected: book == selected,
      selectedColor: context.palette.onAccent,
      selectedTileColor: context.palette.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      title: Text(book.name, style: const TextStyle(fontSize: 15)),
      onTap: () => onSelect(book),
    ),
  );
}
