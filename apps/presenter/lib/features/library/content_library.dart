import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/library/jumping_list.dart';
import 'package:presenter/features/library/library_query_notifier.dart';
import 'package:presenter/features/library/library_search_field.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';

class ContentLibrary extends ConsumerWidget {
  const new({
    required this.section,
    required this.searchFocus,
    required this.searchHint,
    required this.heading,
    required this.emptyMessage,
    required this.createLabel,
    required this.onCreate,
    required this.tiles,
    required this.items,
    this.extraAction,
    super.key,
  });

  final LibrarySection section;
  final FocusNode searchFocus;
  final String searchHint;
  final String heading;
  final String emptyMessage;
  final String createLabel;
  final VoidCallback onCreate;
  final AsyncValue<List<Widget>> tiles;
  final List<Markable> items;
  final Widget? extraAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MarkableList(
    items: items,
    query: ref.watch(libraryQueryProvider(section)),
    searchFocus: searchFocus,
    storageId: 'first-row-${section.name}',
    builder: (scroll, firstRow) =>
        _library(context, ref, _list(scroll, firstRow)),
  );

  Widget _library(
    BuildContext context,
    WidgetRef ref,
    Widget Function(List<Widget> tiles) list,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: LibrarySearchField(
          section: section,
          hint: searchHint,
          focusNode: searchFocus,
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
        child: Text(
          heading,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: context.palette.mutedText),
        ),
      ),
      Expanded(child: _results(ref, list)),
      Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Row(
          spacing: Spacing.small,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onCreate,
                icon: const LineIcon(LineIcons.add),
                label: Text(createLabel),
              ),
            ),
            ?switch (extraAction) {
              final action? => Expanded(child: action),
              null => null,
            },
          ],
        ),
      ),
    ],
  );

  Widget _results(WidgetRef ref, Widget Function(List<Widget> tiles) list) {
    final tiles = this.tiles.value;
    if (tiles == null) {
      return this.tiles.hasError
          ? const _Message('No se pudo abrir la biblioteca.')
          : const SizedBox.shrink();
    }
    if (tiles.isEmpty) {
      final isSearching = ref
          .watch(libraryQueryProvider(section))
          .trim()
          .isNotEmpty;
      return _Message(isSearching ? 'Sin resultados' : emptyMessage);
    }
    return list(tiles);
  }

  Widget Function(List<Widget> tiles) _list(
    ScrollController scroll,
    int firstRow,
  ) =>
      (tiles) => JumpingList(
        key: PageStorageKey(section),
        controller: scroll,
        firstRow: firstRow,
        children: tiles,
      );
}

class _Message extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Spacing.medium),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.palette.mutedText),
      ),
    ),
  );
}
