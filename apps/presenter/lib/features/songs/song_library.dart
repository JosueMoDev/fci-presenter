import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/library/content_library.dart';
import 'package:presenter/features/library/library_actions.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/library/library_tile.dart';
import 'package:presenter/features/songs/song_editor.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/songs/widgets/import_songs_button.dart';

class SongLibrary extends ConsumerWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(songMatchesProvider);
    final found = matches.value ?? const <SongMatch>[];
    final isSimilar = found.isNotEmpty && found.first.isSimilar;
    return ContentLibrary(
      section: LibrarySection.songs,
      searchFocus: searchFocus,
      searchHint: 'Buscar una canción…',
      heading: '${isSimilar ? 'Parecidas' : 'Canciones'} · ${found.length}',
      emptyMessage: 'Aún no hay canciones. Agrega la primera.',
      createLabel: 'Nueva canción',
      onCreate: () => showSongEditor(context),
      extraAction: const ImportSongsButton(),
      items: [for (final match in found) markableSong(context, match)],
      count: matches.whenData((matches) => matches.length),
      tileBuilder: (index) => _tile(found[index]),
    );
  }

  Widget _tile(SongMatch match) {
    final content = match.song.toProjectable();
    final matchingLine = switch (match.lineIndex) {
      null => null,
      final index => content.fragments[index],
    };
    return LibraryTile(
      key: ValueKey('open-${match.song.id}'),
      content: content,
      icon: LibrarySection.songs.icon,
      subtitle:
          matchingLine?.text.replaceAll('\n', ' / ') ??
          match.song.artists.join(', '),
      quickFragment: matchingLine,
      quickTooltip: 'Proyectar esta línea',
    );
  }
}
