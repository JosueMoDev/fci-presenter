import 'package:core/core.dart';

class BibleState {
  const new({
    this.settings = const BibleSettings(),
    this.versions = const [],
    this.version,
    this.books = const [],
    this.chapter,
    this.selectedVerse,
    this.openings = 0,
    this.isLoading = false,
    this.failure,
  });

  final BibleSettings settings;
  final List<BibleVersion> versions;
  final BibleVersion? version;
  final List<BibleBook> books;
  final BibleChapter? chapter;
  final int? selectedVerse;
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
        settings: settings.copyWith(versionId: version.id),
        versions: versions,
        version: version,
        books: books,
        chapter: chapter,
        selectedVerse: selectedVerse,
        openings: openings,
      );

  BibleState withChapter(BibleChapter chapter, int? verse) {
    final shown = this.chapter;
    final isSameReading =
        verse == null &&
        shown?.book.id == chapter.book.id &&
        shown?.number == chapter.number;
    return _showing(chapter, verse, isSameReading ? openings : openings + 1);
  }

  BibleState withSelected(int verse) => _showing(chapter, verse, openings);

  BibleState _showing(BibleChapter? chapter, int? verse, int openings) =>
      BibleState(
        settings: settings,
        versions: versions,
        version: version,
        books: books,
        chapter: chapter,
        selectedVerse: verse,
        openings: openings,
      );

  BibleState _copy({
    required bool isLoading,
    required BibleFailure? failure,
    List<BibleVersion>? versions,
  }) => BibleState(
    settings: settings,
    versions: versions ?? this.versions,
    version: version,
    books: books,
    chapter: chapter,
    selectedVerse: selectedVerse,
    openings: openings,
    isLoading: isLoading,
    failure: failure,
  );
}
