import 'package:core/src/songs/domain/song.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'song_match.freezed.dart';

@freezed
abstract class SongMatch with _$SongMatch {
  const factory({
    required Song song,
    int? lineIndex,
    @Default(false) bool isSimilar,
  }) = _SongMatch;
}
