import 'package:core/src/songs/domain/song.dart';
import 'package:core/src/songs/domain/song_background.dart';
import 'package:core/src/songs/domain/song_match.dart';

abstract interface class SongRepository {
  Stream<List<SongMatch>> search(String query);

  Future<Song?> find(String id);

  Future<List<Song>> all();

  Future<void> save(Song song);

  Future<void> addAll(List<Song> songs);

  Future<void> delete(String id);

  Future<Map<String, SongBackground>> backgrounds();

  Future<void> saveBackgrounds(Map<String, SongBackground?> backgrounds);
}
