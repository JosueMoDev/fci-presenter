const _plainLetters = {
  'a': 'áàâäãå',
  'e': 'éèêë',
  'i': 'íìîï',
  'o': 'óòôöõ',
  'u': 'úùûü',
  'n': 'ñ',
  'c': 'ç',
};

final Map<String, String> _withoutAccent = {
  for (final MapEntry(key: plain, value: accented) in _plainLetters.entries)
    for (final letter in accented.split('')) letter: plain,
};

final _marks = RegExp(r'\p{M}', unicode: true);
final _words = RegExp(r'[\p{L}\p{N}\p{M}]+', unicode: true);
final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

List<String> searchWords(String text) => text
    .toLowerCase()
    .replaceAll(_marks, '')
    .split('')
    .map((letter) => _withoutAccent[letter] ?? letter)
    .join()
    .split(_separators)
    .where((word) => word.isNotEmpty)
    .toList();

bool matchesWords(String text, List<String> words) {
  final textWords = searchWords(text);
  return words.every(
    (word) => textWords.any((textWord) => textWord.startsWith(word)),
  );
}

int? matchingLineIndex(List<String> lines, List<String> words) {
  for (final (index, line) in lines.indexed) {
    if (matchesWords(line, words)) return index;
  }
  for (var index = 0; index + 1 < lines.length; index++) {
    if (matchesWords('${lines[index]} ${lines[index + 1]}', words)) {
      return index;
    }
  }
  return null;
}

List<String> writtenWords(String text) => [
  for (final match in _words.allMatches(text))
    if (match[0] case final word? when searchWords(word).isNotEmpty) word,
];
