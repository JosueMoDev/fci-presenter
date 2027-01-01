import 'package:core/src/shared/search_text.dart';
import 'package:core/src/shared/similar_words.dart';
import 'package:core/src/songs/domain/searchable_song.dart';
import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/domain/song_match.dart';

class SongIndex {
  const new _(this._songs, this._vocabulary);

  factory of(List<Song> songs) =>
      SongIndex._from([for (final song in songs) SearchableSong.of(song)]);

  factory _from(List<SearchableSong> songs) => SongIndex._(
    [...songs]..sort((one, other) => one.title.compareTo(other.title)),
    {for (final song in songs) ...song.words},
  );

  static const empty = SongIndex._([], {});
  static const _songsPerTurn = 20;
  static const _minSimilarLength = 4;

  final List<SearchableSong> _songs;
  final Set<String> _vocabulary;

  Future<SongIndex> updated(List<Song> songs) async {
    final known = {for (final entry in _songs) entry.song.id: entry};
    final entries = <SearchableSong>[];
    var prepared = 0;
    for (final song in songs) {
      final before = known[song.id];
      if (before != null && before.song == song) {
        entries.add(before);
        continue;
      }
      entries.add(SearchableSong.of(song));
      if (++prepared % _songsPerTurn == 0) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    return SongIndex._from(entries);
  }

  List<SongMatch> find(String query) {
    final words = searchWords(query);
    if (words.isEmpty) {
      return [for (final entry in _songs) SongMatch(song: entry.song)];
    }
    final starts = [for (final word in words) _startingWith(word)];
    final found = _ranked(
      (song) => song.hasOneOfEach(starts) ? song.placeOf(words) : null,
      isSimilar: false,
    );
    if (found.isNotEmpty) return found;
    final options = [for (final word in words) _similarTo(word)];
    return _ranked((song) => song.placeOfSimilar(options), isSimilar: true);
  }

  Set<String> _startingWith(String word) => {
    for (final known in _vocabulary)
      if (known.startsWith(word)) known,
  };

  Set<String> _similarTo(String word) => {
    for (final known in _vocabulary)
      if (known.startsWith(word) ||
          (word.length >= _minSimilarLength && areSimilarWords(word, known)))
        known,
  };

  List<SongMatch> _ranked(
    SongPlace? Function(SearchableSong song) placeOf, {
    required bool isSimilar,
  }) {
    final byRank = <int, List<SongMatch>>{};
    for (final entry in _songs) {
      final place = placeOf(entry);
      if (place == null) continue;
      byRank
          .putIfAbsent(place.rank, () => [])
          .add(
            SongMatch(
              song: entry.song,
              lineIndex: place.lineIndex,
              isSimilar: isSimilar,
            ),
          );
    }
    return [for (final rank in byRank.keys.toList()..sort()) ...?byRank[rank]];
  }
}
