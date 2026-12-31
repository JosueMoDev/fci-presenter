import 'package:core/src/shared/search_text.dart';
import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/domain/song_overlap.dart';

class ComparableSong {
  new(this.song)
    : labels = {
        ..._labelsOf('artist', song.artists),
        ..._labelsOf('genre', song.genres),
        ..._labelsOf('topic', song.topics),
      },
      _words = searchWords(song.lyrics);

  static const _minPhraseWords = 4;

  final Song song;
  final Map<String, String> labels;
  final List<String> _words;
  late final Map<String, List<int>> _positions = _findPositions();

  static Map<String, String> _labelsOf(String kind, List<String> names) => {
    for (final name in names)
      if (searchWords(name) case final words when words.isNotEmpty)
        '$kind:${words.join(' ')}': name,
  };

  SongOverlap? overlapWith(ComparableSong other) {
    if (other.song.id == song.id) return null;
    final shared = [
      for (final label in labels.keys)
        if (other.labels.containsKey(label)) label,
    ];
    final phrase = _longestPhraseIn(other._words);
    if (shared.isEmpty && phrase == null) return null;
    return SongOverlap(song: other.song, labels: shared, phrase: phrase);
  }

  Map<String, List<int>> _findPositions() {
    final positions = <String, List<int>>{};
    for (final (index, word) in _words.indexed) {
      positions.putIfAbsent(word, () => []).add(index);
    }
    return positions;
  }

  PhraseSpan? _longestPhraseIn(List<String> words) {
    PhraseSpan? longest;
    for (var index = 0; index < words.length; index++) {
      for (final start in _positions[words[index]] ?? const <int>[]) {
        final length = _sharedLength(start, words, index);
        if (length >= _minPhraseWords && length > (longest?.length ?? 0)) {
          longest = (start: start, length: length);
        }
      }
    }
    return longest;
  }

  int _sharedLength(int start, List<String> words, int index) {
    final isInsideOne =
        start > 0 && index > 0 && _words[start - 1] == words[index - 1];
    if (isInsideOne) return 0;
    var length = 0;
    while (start + length < _words.length &&
        index + length < words.length &&
        _words[start + length] == words[index + length]) {
      length++;
    }
    return length;
  }
}
