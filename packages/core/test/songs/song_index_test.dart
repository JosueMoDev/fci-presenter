import 'dart:math';

import 'package:core/core.dart';
import 'package:test/test.dart';

Song _song(String id, String title, String lyrics, [String artist = '']) =>
    Song(
      id: id,
      title: title,
      lyrics: lyrics,
      artists: [if (artist.isNotEmpty) artist],
    );

List<Song> _many(int count) {
  const syllables = ['ma', 'ri', 'so', 'len', 'ta', 'vo', 'que', 'dir'];
  final random = Random(4);
  String word() => [
    for (var part = 0; part < 2 + random.nextInt(3); part++)
      syllables[random.nextInt(syllables.length)],
  ].join();
  String words(int count) => [for (var i = 0; i < count; i++) word()].join(' ');
  return [
    for (var index = 0; index < count; index++)
      _song(
        '$index',
        words(3),
        [for (var line = 0; line < 8; line++) '${words(5)}\n${words(5)}']
            .join('\n\n'),
      ),
  ];
}

int _timeOf(SongIndex index, String query) {
  final watch = Stopwatch()..start();
  index.find(query);
  return watch.elapsedMilliseconds;
}

void main() {
  List<String> idsOf(SongIndex index, String query) => [
    for (final match in index.find(query)) match.song.id,
  ];

  test('052 CA-01 the phrase goes before the loose words', () {
    final index = SongIndex.of([
      _song('loose', 'Aaa', 'Santo\n\nDigno es él\n\nSeñor'),
      _song('line', 'Bbb', 'El Señor es digno y santo'),
      _song('artist', 'Ccc', 'Otra letra', 'Santo Señor'),
      _song('phrase', 'Ddd', 'Uno\n\nEs santo, Señor'),
      _song('title', 'Mi santo Señor', 'Otra letra'),
      _song('starts', 'Santo Señor mío', 'Otra letra'),
      _song('exact', 'Santo Señor', 'Otra letra'),
    ]);
    expect(idsOf(index, 'santo señor'), [
      'exact',
      'starts',
      'title',
      'artist',
      'phrase',
      'line',
      'loose',
    ]);
  });

  test('052 CA-01 every fragment of the lyrics finds its song', () {
    final songs = _many(300);
    final index = SongIndex.of(songs);
    for (final song in songs) {
      final words = searchWords(song.lyrics);
      for (final start in [0, 7, words.length - 4]) {
        final phrase = words.sublist(start, start + 4).join(' ');
        final found = index.find(phrase);
        final place = found.indexWhere((match) => match.song.id == song.id);
        expect(place, isNonNegative, reason: phrase);
        for (final before in found.take(place)) {
          final text = '${before.song.title} ${before.song.lyrics}';
          expect(searchWords(text).join(' '), contains(phrase));
        }
      }
    }
  });

  test('052 CA-03 the line found, also across two lines', () {
    final index = SongIndex.of([
      _song('one', 'Aaa', 'Santo\n\nMi corazón\nentrego\n\na ti Señor'),
    ]);
    int? lineOf(String query) => index.find(query).single.lineIndex;
    expect(lineOf('corazon entrego'), 1);
    expect(lineOf('entrego a ti'), 1);
    expect(lineOf('señor ti'), 2);
    expect(lineOf('aaa'), isNull);
  });

  test('052 CA-02 one wrong letter still finds it, and says so', () {
    final index = SongIndex.of([
      _song('holy', 'Santo es el Señor', 'Digno de adoración'),
      _song('other', 'Canto nuevo', 'Otra letra'),
    ]);
    for (final query in [
      'snto es el señor',
      'sannto es el señor',
      'sento es el señor',
      'satno es el señor',
      'digno de adoracon',
    ]) {
      final found = index.find(query);
      expect(found.first.song.id, 'holy', reason: query);
      expect(found.first.isSimilar, isTrue, reason: query);
    }
    expect(index.find('santo').single.isSimilar, isFalse);
    expect(index.find('sxxto'), isEmpty);
    expect(index.find('zl'), isEmpty);
  });

  test('052 CA-04 searching two thousand songs is quick', () {
    final index = SongIndex.of(_many(2000))..find('maso');
    for (final query in ['m', 'maso', 'maso riso', 'mxso rita']) {
      final times = [
        for (var attempt = 0; attempt < 5; attempt++) _timeOf(index, query),
      ];
      expect(times.reduce(min), lessThan(50), reason: query);
    }
  });

  test('052 CA-07 it follows the changes and keeps the rest', () async {
    final before = SongIndex.of(_many(50));
    final songs = [..._many(50).skip(1), _song('new', 'Nueva', 'Letra nueva')];
    final after = await before.updated(songs);
    expect(idsOf(after, 'nueva'), ['new']);
    expect(after.find(''), hasLength(50));
    expect(idsOf(after, ''), isNot(contains('0')));
  });
}
