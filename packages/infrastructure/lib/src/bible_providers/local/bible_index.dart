import 'package:core/core.dart';
import 'package:infrastructure/src/bible_providers/local/bible_json.dart';

typedef IndexedVerse = ({
  String bookId,
  int chapter,
  VerseText verse,
  String words,
});

List<IndexedVerse> bibleIndexOf(BibleText text) => [
  for (final bookId in spanishBookNames.keys)
    for (final MapEntry(key: chapter, value: blocks)
        in (text[bookId] ?? const <int, List<ChapterBlock>>{}).entries)
      for (final verse in versesOf(blocks))
        (
          bookId: bookId,
          chapter: chapter,
          verse: verse,
          words: _searchable(searchWords(verse.text)),
        ),
];

const _versesPerTurn = 3000;

Future<List<IndexedVerse>> findVerses(
  List<IndexedVerse> index,
  String query,
) async {
  final words = searchWords(query);
  if (words.isEmpty) return const [];
  final phrase = _searchable(words);
  final starts = [for (final word in words) ' $word'];
  final phrases = <IndexedVerse>[];
  final others = <IndexedVerse>[];
  for (final (position, verse) in index.indexed) {
    if (position % _versesPerTurn == _versesPerTurn - 1) {
      await Future<void>.delayed(Duration.zero);
    }
    if (verse.words.contains(phrase)) {
      phrases.add(verse);
    } else if (starts.every(verse.words.contains)) {
      others.add(verse);
    }
  }
  return [...phrases, ...others];
}

String _searchable(List<String> words) => ' ${words.join(' ')}';
