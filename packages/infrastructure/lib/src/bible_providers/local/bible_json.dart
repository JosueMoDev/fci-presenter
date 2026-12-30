import 'dart:convert';
import 'dart:typed_data';

import 'package:core/core.dart';

final _tag = RegExp('<[^>]*>');
final _spaces = RegExp(r'\s+');

typedef BibleText = Map<String, Map<int, List<ChapterBlock>>>;

BibleText bibleTextFrom(Uint8List bytes) {
  final json = jsonDecode(utf8.decode(bytes));
  final books = json is Map<String, Object?> ? _maps(json['books']) : null;
  if (books == null || books.isEmpty) {
    throw const FormatException('Unknown Bible format');
  }
  return {
    for (final book in books)
      if (book['id'] ?? book['usfm'] case final String id)
        id: {
          for (final chapter in _maps(book['chapters']))
            if (_chapterNumber(chapter) case final int number)
              number: chapter.containsKey('items')
                  ? _blocksFromItems(_maps(chapter['items']))
                  : _blocksFromVerses(_maps(chapter['verses'])),
        },
  };
}

int? _chapterNumber(Map<String, Object?> chapter) => switch (chapter) {
  {'number': final int number} => number,
  {'usfm': final String usfm} => int.tryParse(usfm.split('.').last),
  _ => null,
};

List<ChapterBlock> _blocksFromVerses(List<Map<String, Object?>> verses) => [
  for (final verse in verses)
    if (verse case {'number': final int number, 'text': final String text})
      ChapterBlock(
        verses: [VerseText(verse: number, label: '$number', text: text.trim())],
      ),
];

List<ChapterBlock> _blocksFromItems(List<Map<String, Object?>> items) {
  final blocks = <ChapterBlock>[];
  for (final item in items) {
    final text = _plainText(_strings(item['lines']));
    if (text.isEmpty) continue;
    final numbers = _integers(item['verse_numbers']);
    if (item['type'] != 'verse' || numbers.isEmpty) {
      blocks.add(ChapterBlock(heading: text));
      continue;
    }
    final verse = VerseText(
      verse: numbers.first,
      label: numbers.length == 1
          ? '${numbers.first}'
          : '${numbers.first}-${numbers.last}',
      text: text,
    );
    final previous = blocks.lastOrNull;
    final startsParagraph = item['np'] == true;
    if (startsParagraph || previous == null || previous.verses.isEmpty) {
      blocks.add(ChapterBlock(verses: [verse]));
    } else {
      blocks.last = previous.copyWith(verses: [...previous.verses, verse]);
    }
  }
  return blocks;
}

String _plainText(List<String> lines) =>
    lines.join(' ').replaceAll(_tag, '').replaceAll(_spaces, ' ').trim();

List<Map<String, Object?>> _maps(Object? value) => value is List<Object?>
    ? value.whereType<Map<String, Object?>>().toList()
    : const [];

List<String> _strings(Object? value) =>
    value is List<Object?> ? value.whereType<String>().toList() : const [];

List<int> _integers(Object? value) =>
    value is List<Object?> ? value.whereType<int>().toList() : const [];
