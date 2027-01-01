import 'package:core/src/shared/projectable_lines.dart';
import 'package:core/src/shared/search_text.dart';
import 'package:core/src/songs/domain/song.dart';

typedef SongPlace = ({int rank, int? lineIndex});

class SearchableSong {
  new _({
    required this.song,
    required this.title,
    required this.artists,
    required this.labels,
    required this.lines,
    required this.lyrics,
  });

  factory of(Song song) {
    final lines = projectableLines(song.lyrics).map(_searchable).toList();
    return SearchableSong._(
      song: song,
      title: _searchable(song.title),
      artists: _searchable(song.artists.join(' ')),
      labels: _searchable([...song.genres, ...song.topics].join(' ')),
      lines: lines,
      lyrics: lines.join(),
    );
  }

  final Song song;
  final String title;
  final String artists;
  final String labels;
  final List<String> lines;
  final String lyrics;
  late final String _names = '$title$artists';
  late final String _everything = '$_names$labels$lyrics';

  late final Set<String> words = _wordsIn(_everything).toSet();

  late final List<String> _nameWords = _wordsIn(_names);
  late final List<List<String>> _lineWords = lines.map(_wordsIn).toList();

  bool hasOneOfEach(List<Set<String>> groups) => groups.every(
    (options) => options.length < words.length
        ? options.any(words.contains)
        : words.any(options.contains),
  );

  SongPlace? placeOf(List<String> words) {
    final phrase = ' ${words.join(' ')}';
    if (title == phrase) return (rank: 0, lineIndex: null);
    if (title.startsWith(phrase)) return (rank: 1, lineIndex: null);
    if (title.contains(phrase)) return (rank: 2, lineIndex: null);
    if (artists.contains(phrase)) return (rank: 3, lineIndex: null);
    final start = lyrics.indexOf(phrase);
    if (start >= 0) return (rank: 4, lineIndex: _lineAt(start));
    final starts = [for (final word in words) ' $word'];
    bool isIn(String text, [String next = '']) =>
        starts.every((start) => text.contains(start) || next.contains(start));

    if (isIn(_names)) return (rank: 5, lineIndex: null);
    if (!isIn(_everything)) return null;
    return _placeInLines(
      (index) => isIn(lines[index]),
      (index) => isIn(lines[index], lines[index + 1]),
    );
  }

  SongPlace? placeOfSimilar(List<Set<String>> similar) {
    bool isIn(Iterable<String> written) =>
        similar.every((options) => written.any(options.contains));

    if (!hasOneOfEach(similar)) return null;
    if (isIn(_nameWords)) return (rank: 5, lineIndex: null);
    return _placeInLines(
      (index) => isIn(_lineWords[index]),
      (index) => isIn(_lineWords[index].followedBy(_lineWords[index + 1])),
    );
  }

  SongPlace _placeInLines(
    bool Function(int index) isInLine,
    bool Function(int index) isInLineAndNext,
  ) {
    for (var index = 0; index < lines.length; index++) {
      if (isInLine(index)) return (rank: 6, lineIndex: index);
    }
    for (var index = 0; index + 1 < lines.length; index++) {
      if (isInLineAndNext(index)) return (rank: 6, lineIndex: index);
    }
    return (rank: 7, lineIndex: null);
  }

  int _lineAt(int place) {
    var end = 0;
    for (final (index, line) in lines.indexed) {
      end += line.length;
      if (place < end) return index;
    }
    return lines.length - 1;
  }

  static List<String> _wordsIn(String text) => [
    for (final word in text.split(' '))
      if (word.isNotEmpty) word,
  ];

  static String _searchable(String text) {
    final words = searchWords(text);
    return words.isEmpty ? '' : ' ${words.join(' ')}';
  }
}
