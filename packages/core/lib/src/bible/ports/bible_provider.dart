import 'package:core/src/bible/domain/bible_book.dart';
import 'package:core/src/bible/domain/bible_chapter.dart';
import 'package:core/src/bible/domain/bible_failure.dart';
import 'package:core/src/bible/domain/bible_matches.dart';
import 'package:core/src/bible/domain/bible_version.dart';
import 'package:core/src/shared/result.dart';

abstract interface class BibleProvider {
  Future<Result<List<BibleVersion>, BibleFailure>> versions();

  Future<Result<List<BibleBook>, BibleFailure>> books(BibleVersion version);

  Future<Result<BibleChapter, BibleFailure>> chapter(
    BibleVersion version,
    BibleBook book,
    int number,
  );

  Future<Result<BibleMatches, BibleFailure>> search(
    BibleVersion version,
    String query,
  );
}
