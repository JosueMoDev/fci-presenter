import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _MockSongRepository extends Mock implements SongRepository;

void main() {
  late _MockSongRepository repository;
  late SaveSong saveSong;

  setUpAll(
    () => registerFallbackValue(const Song(id: '', title: '', lyrics: '')),
  );

  setUp(() {
    repository = _MockSongRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
    saveSong = SaveSong(repository);
  });

  test('saves a clean song with its own identifier', () async {
    final results = [
      for (var time = 0; time < 2; time++)
        await saveSong(
          title: ' Título ',
          lyrics: 'Uno\n\nDos\n',
          artists: ['Ana', ' ana ', ''],
        ),
    ];

    final songs = [
      for (final result in results)
        if (result case Success(:final value)) value,
    ];
    expect(songs.first.title, 'Título');
    expect(songs.first.artists, ['Ana']);
    expect(songs.first.id, matches(RegExp('^[0-9a-f]{8}(-[0-9a-f]{4}){3}-')));
    expect(songs.first.id, isNot(songs.last.id));
    verify(() => repository.save(songs.first)).called(1);
  });

  test('keeps the identifier of an edited song', () async {
    final result = await saveSong(id: 'song', title: 'A', lyrics: 'B');

    expect((result as Success<Song, SaveFailure>).value.id, 'song');
  });

  test('rejects a song without title or lyrics', () async {
    for (final (title, lyrics, reason) in [
      (' ', 'Letra', SaveFailure.missingTitle),
      ('Título', '\n \n', SaveFailure.missingText),
    ]) {
      final result = await saveSong(title: title, lyrics: lyrics);
      expect((result as Failure<Song, SaveFailure>).reason, reason);
    }
    verifyNever(() => repository.save(any()));
  });

  test('reports when the song could not be stored', () async {
    when(() => repository.save(any())).thenThrow(Exception('disk'));

    final result = await saveSong(title: 'A', lyrics: 'B');

    expect((result as Failure<Song, SaveFailure>).reason, SaveFailure.storage);
  });

  test('becomes projectable with one fragment per line', () {
    final content = const Song(
      id: 'song',
      title: 'A',
      lyrics: 'Uno\nDos\n\nTres',
    ).toProjectable();

    expect(content.origin, const ContentOrigin(module: 'songs', id: 'song'));
    expect(content.fragments, const [
      Fragment(id: 'line-1', text: 'Uno\nDos'),
      Fragment(id: 'line-2', text: 'Tres'),
    ]);
  });
}
