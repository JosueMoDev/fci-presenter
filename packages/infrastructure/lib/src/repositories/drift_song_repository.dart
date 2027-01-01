import 'dart:convert';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftSongRepository implements SongRepository {
  const new(this._database);

  static const _batchSize = 100;

  final LibraryDatabase _database;

  @override
  Stream<List<SongMatch>> search(String query) {
    final words = searchWords(query);
    final rows = words.isEmpty ? _allRows() : _matchingRows(words);
    return rows.watch().asyncMap((rows) async {
      final songs = await _songsFrom(rows);
      if (words.isEmpty) {
        return [for (final song in _byTitle(songs)) SongMatch(song: song)];
      }
      return [for (final song in songs) SongMatch.of(song, query)];
    });
  }

  @override
  Future<Song?> find(String id) async {
    final row = await (_database.select(
      _database.songRows,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return (await _songsFrom([row])).first;
  }

  @override
  Future<void> save(Song song) => _database.transaction(() async {
    await _database
        .into(_database.songRows)
        .insertOnConflictUpdate(
          SongRow(id: song.id, title: song.title, lyrics: song.lyrics),
        );
    await (_database.delete(
      _database.songLabelRows,
    )..where((table) => table.songId.equals(song.id))).go();
    await _database.customStatement(
      'DELETE FROM song_search WHERE song_id = ?',
      [song.id],
    );
    await _database.batch((batch) => _addDetails(batch, song));
  });

  @override
  Future<List<Song>> all() async => await _songsFrom(await _allRows().get());

  @override
  Future<void> addAll(List<Song> songs) => _database.transaction(() async {
    final ids = _database.songRows.id;
    final known =
        await (_database.selectOnly(_database.songRows)..addColumns([ids]))
            .map((row) => row.read(ids))
            .get()
            .then((ids) => ids.toSet());
    final added = {
      for (final song in songs)
        if (!known.contains(song.id)) song.id: song,
    }.values.toList();
    for (var start = 0; start < added.length; start += _batchSize) {
      await _database.batch((batch) {
        for (final song in added.skip(start).take(_batchSize)) {
          batch.insert(
            _database.songRows,
            SongRow(id: song.id, title: song.title, lyrics: song.lyrics),
          );
          _addDetails(batch, song);
        }
      });
    }
  });

  @override
  Future<void> delete(String id) => _database.transaction(() async {
    await (_database.delete(
      _database.songRows,
    )..where((table) => table.id.equals(id))).go();
    await _database.customStatement(
      'DELETE FROM song_search WHERE song_id = ?',
      [id],
    );
    await _database.removeFromService(
      ContentOrigin(module: Song.module, id: id),
    );
  });

  @override
  Future<Map<String, SongBackground>> backgrounds() async {
    final rows = await _database.select(_database.songBackgroundRows).get();
    return {
      for (final row in rows) row.songId: ?_backgroundFrom(row.background),
    };
  }

  @override
  Future<void> saveBackgrounds(Map<String, SongBackground?> backgrounds) =>
      _database.transaction(() async {
        for (final MapEntry(key: id, value: background)
            in backgrounds.entries) {
          if (background == null) {
            await (_database.delete(
              _database.songBackgroundRows,
            )..where((table) => table.songId.equals(id))).go();
          } else {
            await _database
                .into(_database.songBackgroundRows)
                .insertOnConflictUpdate(
                  SongBackgroundRow(
                    songId: id,
                    background: jsonEncode(background.toJson()),
                  ),
                );
          }
        }
      });

  SongBackground? _backgroundFrom(String written) {
    try {
      return SongBackground.tryFromJson(jsonDecode(written));
    } on FormatException {
      return null;
    }
  }

  Selectable<SongRow> _allRows() => _database
      .customSelect(
        'SELECT * FROM song_rows',
        readsFrom: {_database.songRows, _database.songLabelRows},
      )
      .asyncMap(_database.songRows.mapFromRow);

  Selectable<SongRow> _matchingRows(List<String> words) {
    final expression = words.map((word) => '"$word"*').join(' ');
    return _database
        .customSelect(
          'SELECT song_rows.* FROM song_search '
          'JOIN song_rows ON song_rows.id = song_search.song_id '
          'WHERE song_search MATCH ?1 '
          'ORDER BY '
          'song_rows.id IN '
          '(SELECT song_id FROM song_search WHERE song_search MATCH ?2) DESC, '
          'song_rows.id IN '
          '(SELECT song_id FROM song_search WHERE song_search MATCH ?3) DESC, '
          'song_search.rank, song_rows.title',
          variables: [
            Variable(expression),
            Variable('{title} : ($expression)'),
            Variable('{artists} : ($expression)'),
          ],
          readsFrom: {_database.songRows, _database.songLabelRows},
        )
        .asyncMap(_database.songRows.mapFromRow);
  }

  Future<List<Song>> _songsFrom(List<SongRow> rows) async {
    final labels = await (_database.select(
      _database.songLabelRows,
    )..orderBy([(table) => OrderingTerm(expression: table.position)])).get();
    final bySong = <String, List<SongLabelRow>>{};
    for (final label in labels) {
      bySong.putIfAbsent(label.songId, () => []).add(label);
    }

    List<String> names(String songId, SongLabelKind kind) => [
      for (final label in bySong[songId] ?? const <SongLabelRow>[])
        if (label.kind == kind) label.name,
    ];

    return [
      for (final row in rows)
        Song(
          id: row.id,
          title: row.title,
          lyrics: row.lyrics,
          artists: names(row.id, SongLabelKind.artist),
          genres: names(row.id, SongLabelKind.genre),
          topics: names(row.id, SongLabelKind.topic),
        ),
    ];
  }

  List<Song> _byTitle(List<Song> songs) {
    final titles = {
      for (final song in songs) song.id: searchWords(song.title).join(' '),
    };
    String key(Song song) => titles[song.id] ?? '';
    return [...songs]..sort((a, b) => key(a).compareTo(key(b)));
  }

  Iterable<SongLabelRow> _labels(
    String songId,
    SongLabelKind kind,
    List<String> names,
  ) => names.indexed.map(
    (label) => SongLabelRow(
      songId: songId,
      kind: kind,
      position: label.$1,
      name: label.$2,
    ),
  );

  void _addDetails(Batch batch, Song song) => batch
    ..insertAll(_database.songLabelRows, [
      ..._labels(song.id, SongLabelKind.artist, song.artists),
      ..._labels(song.id, SongLabelKind.genre, song.genres),
      ..._labels(song.id, SongLabelKind.topic, song.topics),
    ])
    ..customStatement(
      'INSERT INTO song_search (song_id, title, artists, labels, lyrics) '
      'VALUES (?, ?, ?, ?, ?)',
      [
        song.id,
        song.title,
        song.artists.join(' '),
        [...song.genres, ...song.topics].join(' '),
        song.lyrics,
      ],
    );
}
