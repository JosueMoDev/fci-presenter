import 'dart:convert';

import 'package:core/core.dart';
import 'package:test/test.dart';

const Map<String, Object> _anthem = {
  'id': 'a1',
  'title': ' Cuán grande ',
  'lyrics': 'Señor mi Dios\r\nal contemplar\n\nMi corazón',
  'artists': ['José', 'jose', ' '],
  'genres': ['Himno'],
  'topics': ['Adoración'],
};

List<int> _file(List<Object?> songs, {Object? version = 1}) => utf8.encode(
  jsonEncode({'format': 'fci-songs', 'version': version, 'songs': songs}),
);

void main() {
  test('044 CA-01 it reads everything, with accents and lines', () {
    final file = SongFile.tryRead([
      0xEF,
      0xBB,
      0xBF,
      ..._file([_anthem]),
    ]);
    final song = file?.songs.single;
    expect(song?.title, 'Cuán grande');
    expect(song?.artists, ['José']);
    expect(song?.genres, ['Himno']);
    expect(song?.topics, ['Adoración']);
    expect(song?.toProjectable().fragments.map((it) => it.text), [
      'Señor mi Dios\nal contemplar',
      'Mi corazón',
    ]);
  });

  test('044 CA-06 a bad song does not stop the others', () {
    final file = SongFile.tryRead(
      _file([
        {..._anthem}..remove('id'),
        {..._anthem, 'title': ' '},
        {..._anthem, 'lyrics': '\n \n'},
        {..._anthem, 'artists': 'José'},
        7,
        _anthem,
      ]),
    );
    expect(file?.songs, hasLength(1));
    expect(file?.unreadable, [
      (name: 'Cuán grande', problem: SongFileProblem.missingId),
      (name: 'Canción 2', problem: SongFileProblem.missingTitle),
      (name: 'Cuán grande', problem: SongFileProblem.missingLyrics),
      (name: 'Cuán grande', problem: SongFileProblem.invalid),
      (name: 'Canción 5', problem: SongFileProblem.invalid),
    ]);
  });

  test('044 CA-07 any other file is rejected', () {
    for (final bytes in [
      <int>[],
      [0xFF, 0xD8, 0xFF],
      utf8.encode('Señor mi Dios'),
      utf8.encode('[]'),
      utf8.encode('{"songs": []}'),
      _file([_anthem], version: 2),
    ]) {
      expect(SongImport.tryRead(bytes, library: const []), isNull);
    }
  });

  test('044 CA-03 CA-04 what is known is not repeated nor replaced', () {
    const changed = Song(id: 'a1', title: 'Otro título', lyrics: 'Otra letra');
    const typed = Song(id: 'x', title: 'Cuan Grande', lyrics: 'senor mi dios');
    final songs = SongImport.tryRead(
      _file([
        _anthem,
        {..._anthem, 'id': 'b1', 'lyrics': 'Señor, mi Dios'},
        {..._anthem, 'id': 'c1', 'lyrics': 'Una letra distinta'},
        {..._anthem, 'id': 'd1', 'lyrics': 'una letra distinta.'},
        {..._anthem, 'id': 'c1', 'title': 'Repite identificador'},
      ]),
      library: const [changed, typed],
    );
    expect(songs?.newSongs.map((song) => song.id), ['c1']);
    expect(songs?.knownCount, 4);
  });
}
