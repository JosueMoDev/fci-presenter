import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/features/library/content_library.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/library/library_tile.dart';
import 'package:presenter/features/songs/song_editor.dart';
import 'package:presenter/features/songs/song_providers.dart';

class SongLibrary extends ConsumerWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(songMatchesProvider);
    return ContentLibrary(
      section: LibrarySection.songs,
      searchFocus: searchFocus,
      searchHint: 'Buscar una canción…',
      heading: 'Canciones · ${matches.value?.length ?? 0}',
      emptyMessage: 'Aún no hay canciones. Agrega la primera.',
      createLabel: 'Nueva canción',
      onCreate: () => showSongEditor(context),
      tiles: matches.whenData(
        (matches) => [for (final match in matches) _tile(match)],
      ),
    );
  }

  Widget _tile(SongMatch match) {
    final content = match.song.toProjectable();
    final lineIndex = match.lineIndex;
    final matchingLine = lineIndex == null
        ? null
        : content.fragments[lineIndex];
    return LibraryTile(
      key: ValueKey('open-${match.song.id}'),
      content: content,
      icon: LibrarySection.songs.icon,
      subtitle:
          matchingLine?.text.replaceAll('\n', ' / ') ??
          [
            ...match.song.artists,
            lineCountLabel(content.fragments.length),
          ].join(' · '),
      quickFragment: matchingLine,
      quickTooltip: 'Proyectar esta línea',
    );
  }
}
