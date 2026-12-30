import 'package:core/core.dart';

typedef VerseSelection = ({int first, int last});

class BibleState {
  const new({
    this.versions = const [],
    this.version,
    this.books = const [],
    this.chapter,
    this.selection,
    this.passage,
    this.openings = 0,
    this.isLoading = false,
    this.failure,
  });

  final List<BibleVersion> versions;
  final BibleVersion? version;
  final List<BibleBook> books;
  final BibleChapter? chapter;
  final VerseSelection? selection;
  final VerseId? passage;
  final int openings;
  final bool isLoading;
  final BibleFailure? failure;

  BibleState loading() => _copy(isLoading: true, failure: null);

  BibleState failed(BibleFailure failure) =>
      _copy(isLoading: false, failure: failure);

  BibleState loaded(List<BibleVersion> versions) =>
      _copy(isLoading: false, failure: null, versions: versions);

  BibleState withVersion(BibleVersion version, List<BibleBook> books) =>
      BibleState(
        versions: versions,
        version: version,
        books: books,
        chapter: chapter,
        selection: selection,
        passage: passage,
        openings: openings,
      );

  BibleState withChapter(
    BibleChapter chapter,
    VerseSelection? selection, {
    VerseId? passage,
  }) {
    final shown = this.chapter;
    final isSameReading =
        selection == null &&
        shown?.book.id == chapter.book.id &&
        shown?.number == chapter.number;
    return _showing(
      chapter,
      selection,
      isSameReading ? openings : openings + 1,
      passage: passage,
    );
  }

  BibleState reopened() => _showing(chapter, null, openings + 1);

  BibleState withSelected(VerseSelection selection) =>
      _showing(chapter, selection, openings);

  BibleState _showing(
    BibleChapter? chapter,
    VerseSelection? selection,
    int openings, {
    VerseId? passage,
  }) => BibleState(
    versions: versions,
    version: version,
    books: books,
    chapter: chapter,
    selection: selection,
    passage: passage,
    openings: openings,
  );

  BibleState _copy({
    required bool isLoading,
    required BibleFailure? failure,
    List<BibleVersion>? versions,
  }) => BibleState(
    versions: versions ?? this.versions,
    version: version,
    books: books,
    chapter: chapter,
    selection: selection,
    passage: passage,
    openings: openings,
    isLoading: isLoading,
    failure: failure,
  );
}
