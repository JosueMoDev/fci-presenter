import 'package:core/core.dart';

const _accents = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

bool matchesSearch(ProjectableContent content, String query) {
  final text = [
    content.title,
    for (final fragment in content.fragments) fragment.text,
  ].join(' ');
  return _normalized(text).contains(_normalized(query));
}

String _normalized(String text) => text
    .toLowerCase()
    .split('')
    .map((character) => _accents[character] ?? character)
    .where((character) => RegExp(r'[a-z0-9\s]').hasMatch(character))
    .join()
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');
