import 'package:core/src/bible/domain/bible_book.dart';
import 'package:core/src/bible/domain/bible_chapter.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_matches.freezed.dart';

@freezed
abstract class VerseMatch with _$VerseMatch {
  const factory({
    required BibleBook book,
    required int chapter,
    required VerseText verse,
  }) = _VerseMatch;

  const new _();

  String get citation => '${book.name} $chapter:${verse.label}';
}

@freezed
abstract class BibleMatches with _$BibleMatches {
  const factory({
    @Default(<VerseMatch>[]) List<VerseMatch> shown,
    @Default(0) int total,
  }) = _BibleMatches;
}
