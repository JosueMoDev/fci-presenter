import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/domain/song_match.dart';

abstract interface class SongRepository {
  Stream<List<SongMatch>> search(String query);

  Future<Song?> find(String id);

  Future<void> save(Song song);

  Future<void> delete(String id);
}
