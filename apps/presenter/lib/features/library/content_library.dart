import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/library/content_search.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/library/library_tile.dart';
import 'package:presenter/features/projection/sample_providers.dart';

class ContentLibrary extends ConsumerStatefulWidget {
  const new({required this.section, required this.searchFocus, super.key});

  final LibrarySection section;
  final FocusNode searchFocus;

  @override
  ConsumerState<ContentLibrary> createState() => _ContentLibraryState();
}

class _ContentLibraryState extends ConsumerState<ContentLibrary> {
  final _search = TextEditingController();

  bool get _isSongs => widget.section == LibrarySection.songs;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contents = [
      for (final content in ref.watch(availableContentsProvider))
        if (LibrarySection.ofModule(content.origin.module) == widget.section &&
            matchesSearch(content, _search.text))
          content,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _leaveSearch,
            },
            child: TextField(
              controller: _search,
              focusNode: widget.searchFocus,
              onChanged: (_) => setState(() {}),
              onTapOutside: (_) => widget.searchFocus.unfocus(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, size: 20),
                hintText: _isSongs
                    ? 'Buscar una canción…'
                    : 'Buscar un anuncio…',
                suffixText: '⌘ K',
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _isSongs ? 'Todas las canciones' : 'Todos los anuncios',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ),
              Text('${contents.length}'),
            ],
          ),
        ),
        Expanded(child: _results(contents)),
      ],
    );
  }

  Widget _results(List<ProjectableContent> contents) {
    if (contents.isEmpty) {
      return const Center(child: Text('Sin resultados'));
    }
    return ListView(
      primary: false,
      padding: const EdgeInsets.all(Spacing.small),
      children: [
        for (final content in contents)
          LibraryTile(content: content, icon: widget.section.icon),
      ],
    );
  }

  void _leaveSearch() {
    setState(_search.clear);
    widget.searchFocus.unfocus();
  }
}
