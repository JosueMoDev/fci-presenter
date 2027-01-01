import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:infrastructure/src/background/background_task.dart';
import 'package:infrastructure/src/bible_providers/local/bible_files.dart';
import 'package:infrastructure/src/bible_providers/local/bible_index.dart';
import 'package:infrastructure/src/bible_providers/local/bible_json.dart';
import 'package:infrastructure/src/bible_providers/local/local_bibles.dart';

typedef _LocalBible = ({BibleText text, List<IndexedVerse> index});

class LocalBibleProvider implements BibleProvider {
  new(this._files);

  static const _shownMatches = 100;

  final BibleFiles _files;
  final _bibles = <String, Future<_LocalBible>>{};

  @override
  Future<Result<List<BibleVersion>, BibleFailure>> versions() =>
      _guarded(() async {
        final names = await _files.names();
        return [
          for (final MapEntry(key: name, value: version) in localBibles.entries)
            if (names.contains(name)) version,
        ];
      });

  @override
  Future<Result<List<BibleBook>, BibleFailure>> books(BibleVersion version) =>
      _guarded(() async => _booksIn((await _bibleOf(version)).text));

  @override
  Future<Result<BibleChapter, BibleFailure>> chapter(
    BibleVersion version,
    BibleBook book,
    int number,
  ) => _guarded(() async {
    final blocks = (await _bibleOf(version)).text[book.id]?[number];
    if (blocks == null) throw const FormatException('Missing chapter');
    return BibleChapter(
      version: version,
      book: book,
      number: number,
      blocks: blocks,
    );
  });

  @override
  Future<Result<BibleMatches, BibleFailure>> search(
    BibleVersion version,
    String query,
  ) => _guarded(() async {
    final books = {
      for (final book in _booksIn((await _bibleOf(version)).text))
        book.id: book,
    };
    final found = await findVerses((await _bibleOf(version)).index, query);
    return BibleMatches(
      total: found.length,
      shown: [
        for (final match in found.take(_shownMatches))
          if (books[match.bookId] case final book?)
            VerseMatch(book: book, chapter: match.chapter, verse: match.verse),
      ],
    );
  });

  List<BibleBook> _booksIn(BibleText text) {
    final ids = spanishBookNames.keys.toList();
    final firstOfNewTestament = ids.indexOf('MAT');
    return [
      for (final (index, id) in ids.indexed)
        if (text[id] case final chapters? when chapters.isNotEmpty)
          BibleBook(
            id: id,
            name: spanishBookNames[id] ?? id,
            testament: index < firstOfNewTestament
                ? Testament.old
                : Testament.newer,
            chapterCount: chapters.keys.reduce(max),
          ),
    ];
  }

  Future<_LocalBible> _bibleOf(BibleVersion version) async {
    final loading = _bibles[version.id] ??= _load(version);
    try {
      return await loading;
    } on Object {
      unawaited(_bibles.remove(version.id));
      rethrow;
    }
  }

  Future<_LocalBible> _load(BibleVersion version) async {
    final name = localBibles.entries
        .where((entry) => entry.value.id == version.id)
        .map((entry) => entry.key)
        .firstOrNull;
    if (name == null) throw const FormatException('Unknown version');
    return await _parseInBackground(await _files.read(name));
  }

  Future<Result<T, BibleFailure>> _guarded<T>(
    Future<T> Function() request,
  ) async {
    try {
      return Success(await request());
    } on Exception {
      return const Failure(BibleFailure.unavailable);
    }
  }
}

Future<_LocalBible> _parseInBackground(Uint8List bytes) => runInBackground(() {
  final text = bibleTextFrom(bytes);
  return (text: text, index: bibleIndexOf(text));
});
