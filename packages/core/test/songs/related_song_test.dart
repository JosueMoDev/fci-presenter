import 'package:core/core.dart';
import 'package:test/test.dart';

Song _song(
  String title, {
  String lyrics = '',
  List<String> artists = const [],
  List<String> genres = const [],
  List<String> topics = const [],
}) => Song(
  id: title,
  title: title,
  lyrics: lyrics,
  artists: artists,
  genres: genres,
  topics: topics,
);

List<RelatedSong> _relatedTo(Song open, List<Song> others) {
  final comparable = ComparableSong(open);
  return rankRelated(comparable, [
    for (final song in [open, ...others])
      ?comparable.overlapWith(ComparableSong(song)),
  ], songCount: others.length + 1);
}

List<String> _titles(List<RelatedSong> related) => [
  for (final item in related) item.song.title,
];

void main() {
  test('035 CA-01 CA-04 it says what each one shares', () {
    final open = _song(
      'Abierta',
      artists: ['Marcos Witt'],
      genres: ['Adoración'],
      topics: ['Cruz'],
      lyrics: 'Grande es tu fidelidad\ncada día',
    );
    final related = _relatedTo(open, [
      _song('Artista', artists: ['Marcos Witt', 'Coro']),
      _song('Género', genres: ['Adoración']),
      _song('Tema', topics: ['Cruz']),
      _song('Letra', lyrics: 'Señor, ¡grande es tu fidelidad!'),
      _song('Nada', artists: ['Otro'], lyrics: 'Fidelidad grande tu día'),
    ]);

    expect(
      {for (final item in related) item.song.title: (item.labels, item.phrase)}
          .toString(),
      {
        'Artista': (['Marcos Witt'], null),
        'Género': (['Adoración'], null),
        'Letra': (<String>[], 'Grande es tu fidelidad'),
        'Tema': (['Cruz'], null),
      }.toString(),
    );
  });

  test('035 CA-02 accents and capitals do not matter', () {
    final open = _song('Abierta', genres: ['Adoración']);

    expect(
      _titles(
        _relatedTo(open, [
          _song('Otra', genres: ['adoracion']),
        ]),
      ),
      ['Otra'],
    );
  });

  test('035 CA-03 what few songs share counts more', () {
    final open = _song('Abierta', genres: ['Alabanza'], topics: ['Pan']);
    final related = _relatedTo(open, [
      for (final title in ['Ana', 'Bea', 'Coro', 'Día', 'Eco', 'Fe'])
        _song(title, genres: ['Alabanza']),
      _song('Zeta', topics: ['Pan']),
      _song('Yugo', genres: ['Alabanza'], topics: ['Pan']),
    ]);

    expect(_titles(related), ['Yugo', 'Zeta', 'Ana', 'Bea', 'Coro']);
  });

  test('035 CA-07 with nothing in common there is none', () {
    expect(_relatedTo(_song('Abierta'), [_song('Otra')]), isEmpty);
  });

  test('035 CA-11 four words in a row count and loose ones do not', () {
    final open = _song('Abierta', lyrics: 'Santo, santo\n\nes el Señor');

    expect(
      _relatedTo(open, [_song('Tres', lyrics: 'santo es el rey')]),
      isEmpty,
    );
    expect(
      _relatedTo(open, [_song('Sueltas', lyrics: 'Señor el es santo')]),
      isEmpty,
    );
    final related = _relatedTo(open, [
      _song('Cuatro', lyrics: 'Tú, santo es el SENOR'),
    ]);
    expect(related.single.phrase, 'santo es el Señor');
  });

  test('035 a long phrase is shortened', () {
    const lyrics = 'uno dos tres cuatro cinco seis siete ocho nueve diez';
    final related = _relatedTo(_song('Abierta', lyrics: lyrics), [
      _song('Otra', lyrics: lyrics),
    ]);

    expect(related.single.phrase, 'uno dos tres cuatro cinco seis siete ocho…');
  });

  test('035 CA-10 comparing with 2000 songs is quick', () {
    final songs = [
      for (var number = 0; number < 2000; number++)
        ComparableSong(
          _song(
            'Canto $number',
            genres: ['Alabanza'],
            lyrics: [
              for (var word = 0; word < 250; word++)
                'palabra${(number * 7 + word * word) % 900}',
            ].join(' '),
          ),
        ),
    ];
    final watch = Stopwatch()..start();
    final overlaps = [for (final song in songs) ?songs.first.overlapWith(song)];
    final related = rankRelated(songs.first, overlaps, songCount: songs.length);

    expect(related, hasLength(5));
    expect(watch.elapsedMilliseconds, lessThan(1000));
    printOnFailure('${watch.elapsedMilliseconds} ms');
  });
}
