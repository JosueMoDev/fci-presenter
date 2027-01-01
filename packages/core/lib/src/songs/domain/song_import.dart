import 'package:core/src/shared/search_text.dart';
import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/domain/song_file.dart';

class SongImport {
  const new({
    required this.newSongs,
    required this.knownCount,
    required this.unreadable,
  });

  factory of(SongFile file, {required List<Song> library}) {
    final ids = <String>{};
    final byTitle = <String, List<Song>>{};
    bool isKnown(Song song) =>
        ids.contains(song.id) ||
        (byTitle[_key(song.title)] ?? const []).any(
          (other) => _key(other.lyrics) == _key(song.lyrics),
        );
    void remember(Song song) {
      ids.add(song.id);
      byTitle.putIfAbsent(_key(song.title), () => []).add(song);
    }

    library.forEach(remember);
    final newSongs = <Song>[];
    for (final song in file.songs) {
      if (isKnown(song)) continue;
      remember(song);
      newSongs.add(song);
    }
    return SongImport(
      newSongs: newSongs,
      knownCount: file.songs.length - newSongs.length,
      unreadable: file.unreadable,
    );
  }

  static SongImport? tryRead(List<int> bytes, {required List<Song> library}) {
    final file = SongFile.tryRead(bytes);
    return file == null ? null : SongImport.of(file, library: library);
  }

  final List<Song> newSongs;
  final int knownCount;
  final List<UnreadableSong> unreadable;

  static String _key(String text) => searchWords(text).join(' ');
}
