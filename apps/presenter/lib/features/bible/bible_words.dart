import 'package:core/core.dart';

const _minLetters = 3;
final _digit = RegExp(r'\d');

String? bibleWordsOf(String query, List<BibleBook> books) {
  if (searchWords(query).join().length < _minLetters) return null;
  final isReference =
      query.contains(_digit) && BibleReference.parse(query, books) != null;
  return isReference ? null : query;
}

String bibleMatchesLabel(BibleMatches matches) => switch (matches) {
  BibleMatches(total: 0) => 'Sin resultados',
  BibleMatches(:final total, :final shown) when total > shown.length =>
    'Primeros ${shown.length} de $total versículos',
  BibleMatches(total: 1) => '1 versículo',
  BibleMatches(:final total) => '$total versículos',
};
