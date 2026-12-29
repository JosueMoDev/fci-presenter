import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

const _praise = Song(
  id: 'praise',
  title: 'Canta mi alma',
  lyrics: 'Con todo el corazón\n\nPara siempre cantaré',
  artists: ['Ana Ruiz', 'Coro Central'],
  genres: ['Adoración'],
  topics: ['Gratitud'],
);
const _byArtist = Song(
  id: 'artist',
  title: 'Otra',
  lyrics: 'Una letra',
  artists: ['Corazón Vivo'],
);
const _byTitle = Song(id: 'title', title: 'Corazón nuevo', lyrics: 'Un texto');

void main() {
  late LibraryStorage storage;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => storage = LibraryStorage.inMemory());
  tearDown(() => storage.close());

  Future<List<String>> idsFor(String query) async => [
    for (final match in await storage.songs.search(query).first) match.song.id,
  ];

  group('Songs', () {
    setUp(() async {
      for (final song in [_praise, _byArtist, _byTitle]) {
        await storage.songs.save(song);
      }
    });

    test('keeps every detail of a song', () async {
      expect(await storage.songs.find('praise'), _praise);
      expect(await storage.songs.find('missing'), isNull);
    });

    test('lists every song by title without a search', () async {
      expect(await idsFor(' '), ['praise', 'title', 'artist']);
    });

    test('orders the results by title, artist and lyrics', () async {
      expect(await idsFor('corazon'), ['title', 'artist', 'praise']);
    });

    test('finds by genre, topic, unfinished word and split phrase', () async {
      for (final query in [
        'adoracion',
        'GRATITUD',
        'siemp',
        'el corazón, para siempre',
        'alma ruiz',
      ]) {
        expect(await idsFor(query), ['praise'], reason: query);
      }
    });

    test('symbols in the search do not fail', () async {
      expect(await idsFor('"corazón* (nuevo) AND'), isEmpty);
      expect(await idsFor('"corazón* (nuevo)'), ['title']);
      expect(await idsFor('¿?'), hasLength(3));
    });

    test('points to the line only when the lyrics match', () async {
      final byLyrics = await storage.songs.search('siempre').first;
      final byTitle = await storage.songs.search('alma').first;

      expect(byLyrics.single.lineIndex, 1);
      expect(byTitle.single.lineIndex, isNull);
    });

    test('an edited song replaces the previous one in the search', () async {
      await storage.songs.save(
        _praise.copyWith(lyrics: 'Texto distinto', artists: ['Luz']),
      );

      expect(await idsFor('siempre'), isEmpty);
      expect(await idsFor('ruiz'), isEmpty);
      expect(await idsFor('distinto luz'), ['praise']);
    });

    test('an open search receives new songs', () async {
      final results = storage.songs
          .search('corazon')
          .map((matches) => matches.length);
      final expectation = expectLater(results, emitsInOrder([3, 4]));
      await pumpEventQueue();

      await storage.songs.save(_byTitle.copyWith(id: 'new'));

      await expectation;
    });
  });

  test('saves, edits and lists announcements', () async {
    final retreat = Announcement(
      id: 'retreat',
      title: 'Retiro',
      text: 'Uno\n\nDos',
      expiresOn: DateTime(2027, 1, 10),
    );
    const welcome = Announcement(id: 'w', title: 'bienvenidos', text: 'Hola');
    await storage.announcements.save(retreat);
    await storage.announcements.save(welcome);
    expect(await storage.announcements.watchAll().first, [welcome, retreat]);

    final edited = retreat.copyWith(expiresOn: null, text: 'Tres');
    await storage.announcements.save(edited);
    expect(await storage.announcements.find('retreat'), edited);
  });

  test('the library is still there after closing the app', () async {
    final folder = await Directory.systemTemp.createTemp('library');
    addTearDown(() => folder.delete(recursive: true));
    final path = '${folder.path}/new/library.sqlite';

    final before = LibraryStorage.inFile(path);
    await before.songs.save(_praise);
    await before.close();

    final after = LibraryStorage.inFile(path);
    addTearDown(after.close);
    expect(await after.songs.find('praise'), _praise);
    expect((await after.songs.search('siempre').first).single.lineIndex, 1);
  });
}
