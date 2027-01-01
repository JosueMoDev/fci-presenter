import 'package:core/core.dart';

Future<Result<ProjectableContent, BibleFailure>> loadPassage(
  BibleProvider source,
  VerseId id,
) async {
  final versions = await source.versions();
  if (versions case Failure(:final reason)) return Failure(reason);
  final version = _firstOf(versions, (version) => version.id == id.versionId);
  if (version == null) return const Failure(BibleFailure.versionNotFound);

  final books = await source.books(version);
  if (books case Failure(:final reason)) return Failure(reason);
  final book = _firstOf(books, (book) => book.id == id.bookId);
  if (book == null) return const Failure(BibleFailure.unavailable);

  switch (await source.chapter(version, book, id.chapter)) {
    case Failure(:final reason):
      return Failure(reason);
    case Success(value: final chapter):
      final content = chapter.passageContent(id);
      return content.fragments.isEmpty
          ? const Failure(BibleFailure.unavailable)
          : Success(content);
  }
}

T? _firstOf<T>(
  Result<List<T>, BibleFailure> result,
  bool Function(T value) test,
) => switch (result) {
  Success(:final value) => value.where(test).firstOrNull,
  Failure() => null,
};
