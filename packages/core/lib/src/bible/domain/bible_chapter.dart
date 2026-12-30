import 'dart:math';

import 'package:core/src/bible/domain/bible_book.dart';
import 'package:core/src/bible/domain/bible_version.dart';
import 'package:core/src/bible/domain/verse_id.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_chapter.freezed.dart';

@freezed
abstract class VerseText with _$VerseText {
  const factory({
    required int verse,
    required String label,
    required String text,
  }) = _VerseText;

  const new _();

  int get lastVerse => int.tryParse(label.split('-').last) ?? verse;

  bool covers(int number) => number >= verse && number <= lastVerse;
}

@freezed
abstract class ChapterBlock with _$ChapterBlock {
  const factory({
    @Default('') String heading,
    @Default(<VerseText>[]) List<VerseText> verses,
  }) = _ChapterBlock;
}

List<VerseText> versesOf(List<ChapterBlock> blocks) {
  final joined = <int, VerseText>{};
  for (final part in blocks.expand((block) => block.verses)) {
    final previous = joined[part.verse];
    joined[part.verse] = previous == null
        ? part
        : previous.copyWith(text: '${previous.text} ${part.text}');
  }
  return joined.values.toList();
}

@freezed
abstract class BibleChapter with _$BibleChapter {
  const factory({
    required BibleVersion version,
    required BibleBook book,
    required int number,
    required List<ChapterBlock> blocks,
  }) = _BibleChapter;

  const new _();

  static const module = 'bible';

  static const _fragmentPrefix = 'verse-';

  static String fragmentId(int verse) => '$_fragmentPrefix$verse';

  static int? verseOf(Fragment fragment) =>
      fragment.id.startsWith(_fragmentPrefix)
      ? int.tryParse(fragment.id.substring(_fragmentPrefix.length))
      : null;

  String get title => '${book.name} $number';

  String get _reading => '${book.id}.$number';

  bool isSameReadingAs(ContentOrigin origin) =>
      origin.module == module && origin.id.split('/').last == _reading;

  VerseText? verseWith(int number) =>
      verses.where((part) => part.covers(number)).firstOrNull;

  String citation(String label) => '$title:$label · ${version.abbreviation}';

  List<VerseText> get verses => versesOf(blocks);

  ProjectableContent toProjectable() => ProjectableContent(
    origin: ContentOrigin(module: module, id: '${version.id}/$_reading'),
    title: '$title · ${version.abbreviation}',
    fragments: verses.map(_fragmentOf).toList(),
  );

  ProjectableContent? serviceReference(int verse) =>
      passageReference(verse, verse);

  ProjectableContent? passageReference(int from, int to) {
    final first = verseWith(min(from, to));
    final last = verseWith(max(from, to));
    if (first == null || last == null) return null;
    return referenceTo([
      for (var verse = first.verse; verse <= last.lastVerse; verse++) verse,
    ]);
  }

  ProjectableContent? referenceTo(Iterable<int> chosen) {
    final id = VerseId.ofVerses(
      versionId: version.id,
      bookId: book.id,
      chapter: number,
      verses: chosen,
    );
    if (id == null) return null;
    return ProjectableContent(
      origin: ContentOrigin(module: module, id: '$id'),
      title: citation(id.label),
      fragments: const [],
    );
  }

  ProjectableContent passageContent(VerseId id) => toProjectable().copyWith(
    fragments: [
      for (final verse in verses)
        if (id.touches(verse.verse, verse.lastVerse)) _fragmentOf(verse),
    ],
  );

  Fragment _fragmentOf(VerseText verse) => Fragment(
    id: fragmentId(verse.verse),
    text: verse.text,
    citation: citation(verse.label),
  );
}
