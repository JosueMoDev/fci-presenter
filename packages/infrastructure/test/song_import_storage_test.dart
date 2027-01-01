import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late LibraryStorage storage;

  setUp(() => storage = LibraryStorage.inMemory());
  tearDown(() => storage.close());

  const anthem = Song(
    id: 'a1',
    title: 'Cuán grande',
    lyrics: 'Señor mi Dios\n\nMi corazón',
    artists: ['José', 'Ana'],
    genres: ['Himno'],
    topics: ['Adoración'],
  );

  test('044 CA-01 CA-09 imported songs are whole and can be found', () async {
    await storage.songs.addAll(const [anthem]);
    expect(await storage.songs.all(), [anthem]);
    expect(await storage.songs.find('a1'), anthem);
    for (final query in ['cuan', 'jose', 'adoracion', 'corazon']) {
      final found = await storage.songs.search(query).first;
      expect(found.single.song, anthem, reason: query);
    }
  });

  test('044 CA-04 CA-05 it never replaces nor deletes', () async {
    const mine = Song(id: 'a1', title: 'Mía', lyrics: 'Cambiada aquí');
    const other = Song(id: 'z', title: 'Otra', lyrics: 'Sigue aquí');
    const added = Song(id: 'n', title: 'Nueva', lyrics: 'Recién llegada');
    await storage.songs.save(mine);
    await storage.songs.save(other);
    await storage.songs.addAll(const [anthem, added, added]);
    expect(await storage.songs.all(), unorderedEquals([mine, other, added]));
    expect(await storage.songs.search('señor').first, isEmpty);
  });

  test('a saved song is found by its new words only', () async {
    await storage.songs.save(anthem);
    await storage.songs.save(anthem.copyWith(lyrics: 'Otra letra'));
    expect(await storage.songs.search('corazon').first, isEmpty);
    expect(await storage.songs.search('letra').first, hasLength(1));
  });

  test('044 CA-08 two thousand songs come in quickly', () async {
    final folder = await Directory.systemTemp.createTemp('songs');
    addTearDown(() => folder.delete(recursive: true));
    final library = LibraryStorage.inFile('${folder.path}/library.sqlite');
    addTearDown(library.close);
    final bytes = utf8.encode(
      jsonEncode({
        'format': 'fci-songs',
        'version': 1,
        'songs': [
          for (var index = 0; index < 2000; index++)
            {
              'id': 's$index',
              'title': 'Canción número $index',
              'lyrics': List.generate(
                24,
                (line) => 'Línea $line de la canción $index con más palabras',
              ).join('\n'),
              'artists': ['Autor ${index % 90}'],
            },
        ],
      }),
    );
    final clock = Stopwatch()..start();
    final songs = SongImport.tryRead(bytes, library: const []);
    final read = clock.elapsedMilliseconds;
    await library.songs.addAll(songs?.newSongs ?? const []);
    final saved = clock.elapsedMilliseconds;
    final again = SongImport.tryRead(bytes, library: await library.songs.all());
    final repeated = clock.elapsedMilliseconds;
    printOnFailure(
      'leer $read ms, guardar ${saved - read} ms, '
      'repetir ${repeated - saved} ms',
    );
    expect(again?.newSongs, isEmpty);
    expect(again?.knownCount, 2000);
    expect(repeated, lessThan(20000));
  });
}
