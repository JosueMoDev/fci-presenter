import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_book.freezed.dart';

enum Testament { old, newer }

@freezed
abstract class BibleBook with _$BibleBook {
  const factory({
    required String id,
    required String name,
    required Testament testament,
    required int chapterCount,
  }) = _BibleBook;
}
