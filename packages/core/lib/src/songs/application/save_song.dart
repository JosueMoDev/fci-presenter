import 'package:core/src/shared/distinct_names.dart';
import 'package:core/src/shared/new_id.dart';
import 'package:core/src/shared/projectable_lines.dart';
import 'package:core/src/shared/result.dart';
import 'package:core/src/shared/save_failure.dart';
import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/ports/song_repository.dart';

class SaveSong {
  const new(this._repository);

  final SongRepository _repository;

  Future<Result<Song, SaveFailure>> call({
    required String title,
    required String lyrics,
    String? id,
    List<String> artists = const [],
    List<String> genres = const [],
    List<String> topics = const [],
  }) async {
    if (title.trim().isEmpty) return const Failure(SaveFailure.missingTitle);
    if (projectableLines(lyrics).isEmpty) {
      return const Failure(SaveFailure.missingText);
    }
    final song = Song(
      id: id ?? newId(),
      title: title.trim(),
      lyrics: lyrics.trim(),
      artists: distinctNames(artists),
      genres: distinctNames(genres),
      topics: distinctNames(topics),
    );
    try {
      await _repository.save(song);
    } on Exception {
      return const Failure(SaveFailure.storage);
    }
    return Success(song);
  }
}
