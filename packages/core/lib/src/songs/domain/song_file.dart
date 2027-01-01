import 'dart:convert';

import 'package:core/src/shared/distinct_names.dart';
import 'package:core/src/shared/projectable_lines.dart';
import 'package:core/src/songs/domain/song.dart';

enum SongFileProblem { missingId, missingTitle, missingLyrics, invalid }

typedef UnreadableSong = ({String name, SongFileProblem problem});

class SongFile {
  const new({this.songs = const [], this.unreadable = const []});

  factory _of(List<Object?> entries) {
    final songs = <Song>[];
    final unreadable = <UnreadableSong>[];
    for (final (index, entry) in entries.indexed) {
      final (:song, :problem) = _songFrom(entry);
      if (song != null) songs.add(song);
      if (problem != null) {
        unreadable.add((name: _nameOf(entry, index), problem: problem));
      }
    }
    return SongFile(songs: songs, unreadable: unreadable);
  }

  static const format = 'fci-songs';
  static const version = 1;

  final List<Song> songs;
  final List<UnreadableSong> unreadable;

  static SongFile? tryRead(List<int> bytes) {
    try {
      return switch (jsonDecode(utf8.decode(bytes))) {
        {
          'format': format,
          'version': version,
          'songs': final List<Object?> entries,
        } =>
          SongFile._of(entries),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }

  static ({Song? song, SongFileProblem? problem}) _songFrom(Object? entry) {
    ({Song? song, SongFileProblem? problem}) failed(SongFileProblem problem) =>
        (song: null, problem: problem);

    if (entry is! Map<String, Object?>) return failed(SongFileProblem.invalid);
    final artists = _namesIn(entry['artists']);
    final genres = _namesIn(entry['genres']);
    final topics = _namesIn(entry['topics']);
    if (artists == null || genres == null || topics == null) {
      return failed(SongFileProblem.invalid);
    }
    final id = _textIn(entry['id']);
    if (id.isEmpty) return failed(SongFileProblem.missingId);
    final title = _textIn(entry['title']);
    if (title.isEmpty) return failed(SongFileProblem.missingTitle);
    final lyrics = _textIn(entry['lyrics']);
    if (projectableLines(lyrics).isEmpty) {
      return failed(SongFileProblem.missingLyrics);
    }
    return (
      song: Song(
        id: id,
        title: title,
        lyrics: lyrics,
        artists: artists,
        genres: genres,
        topics: topics,
      ),
      problem: null,
    );
  }

  static String _nameOf(Object? entry, int index) {
    final title = entry is Map<String, Object?> ? _textIn(entry['title']) : '';
    return title.isEmpty ? 'Canción ${index + 1}' : title;
  }

  static String _textIn(Object? value) => value is String ? value.trim() : '';

  static List<String>? _namesIn(Object? value) => switch (value) {
    null => const [],
    final List<Object?> names when names.every((name) => name is String) =>
      distinctNames(names.whereType<String>()),
    _ => null,
  };
}
