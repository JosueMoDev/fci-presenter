import 'package:core/src/shared/projectable_lines.dart';
import 'package:core/src/shared/search_text.dart';
import 'package:core/src/songs/domain/song.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'song_match.freezed.dart';

@freezed
abstract class SongMatch with _$SongMatch {
  const factory({required Song song, int? lineIndex}) = _SongMatch;

  factory of(Song song, String query) {
    final words = searchWords(query);
    final description = [
      song.title,
      ...song.artists,
      ...song.genres,
      ...song.topics,
    ].join(' ');
    return SongMatch(
      song: song,
      lineIndex: matchesWords(description, words)
          ? null
          : matchingLineIndex(projectableLines(song.lyrics), words),
    );
  }
}
