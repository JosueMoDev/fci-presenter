import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

final NotifierProvider<BibleNotifier, BibleState> bibleProvider =
    NotifierProvider(BibleNotifier.new);

class BibleNotifier extends Notifier<BibleState> {
  int _lastRequest = 0;
  late Future<void> _ready;

  Future<void> get ready => _ready;

  BibleProvider get _source => ref.read(bibleSourceProvider);

  @override
  BibleState build() {
    _ready = Future.microtask(_start);
    return const BibleState(isLoading: true);
  }

  Future<void> reload() => _ready = _start();

  void showChapter() {
    final chapter = state.chapter;
    if (chapter == null) return;
    ref.read(openContentProvider.notifier).open(chapter.toProjectable());
  }

  Future<void> useVersion(BibleVersion version) async {
    final workspace = ref.read(workspaceProvider);
    final isReading = workspace.content?.origin.module == BibleChapter.module;
    final request = _begin();
    if (!await _loadVersion(version, request)) return;
    final shown = state.chapter;
    if (shown == null) return;
    final book = _bookWith(shown.book.id);
    if (book == null || shown.number > book.chapterCount) return;
    await _loadChapter(
      book,
      shown.number,
      state.selectedVerse,
      request,
      from: workspace.section,
      isReading: isReading,
    );
  }

  Future<void> openChapter(BibleBook book, int number, {int? verse}) =>
      _loadChapter(
        book,
        number,
        verse,
        _begin(),
        from: ref.read(workspaceProvider).section,
      );

  Future<void> openMatch(VerseMatch match) =>
      openChapter(match.book, match.chapter, verse: match.verse.verse);

  Future<void> projectMatch(VerseMatch match) async {
    await openMatch(match);
    final shown = state.chapter;
    final isOpen =
        shown?.book.id == match.book.id && shown?.number == match.chapter;
    if (isOpen && state.failure == null) project(match.verse.verse);
  }

  Future<void> openVerse(VerseId id) async {
    final from = ref.read(workspaceProvider).section;
    await _ready;
    if (state.versions.isEmpty) await reload();
    if (state.versions.isEmpty) return;

    final version = state.versions
        .where((version) => version.id == id.versionId)
        .firstOrNull;
    if (version == null) {
      state = state.failed(BibleFailure.versionNotFound);
      return;
    }
    final next = _begin();
    if (version != state.version && !await _loadVersion(version, next)) return;
    final book = _bookWith(id.bookId);
    if (book == null) {
      state = state.failed(BibleFailure.unavailable);
      return;
    }
    await _loadChapter(book, id.chapter, id.verse, next, from: from);
  }

  Future<void> openNeighbor(int step) async {
    final shown = state.chapter;
    if (shown == null) return;
    final target = neighborOf(shown, step);
    if (target == null) return;
    await openChapter(target.$1, target.$2);
  }

  (BibleBook, int)? neighborOf(BibleChapter shown, int step) {
    final number = shown.number + step;
    if (number >= 1 && number <= shown.book.chapterCount) {
      return (shown.book, number);
    }
    final books = state.books;
    final position = books.indexWhere((book) => book.id == shown.book.id);
    final index = position + step;
    if (position < 0 || index < 0 || index >= books.length) return null;
    final book = books[index];
    return (book, step > 0 ? 1 : book.chapterCount);
  }

  void select(int verse) {
    if (state.chapter != null) state = state.withSelected(verse);
  }

  void project(int verse) {
    final content = state.chapter?.toProjectable();
    final fragment = content?.fragments
        .where((part) => part.id == BibleChapter.fragmentId(verse))
        .firstOrNull;
    if (content == null || fragment == null) return;
    select(verse);
    ref.read(projectionProvider.notifier).project(content, fragment);
  }

  Future<void> _start() async {
    final request = _begin();
    try {
      final settings = await ref.read(bibleSettingsStoreProvider).load();
      if (!_isCurrent(request)) return;
      state = BibleState(settings: settings, isLoading: true);
    } on Exception {
      if (!_isCurrent(request)) return;
    }
    final versions = await _wait(_source.versions(), request);
    if (versions == null) return;
    state = state.loaded(versions);
    final version =
        versions
            .where((version) => version.id == state.settings.versionId)
            .firstOrNull ??
        versions.firstOrNull;
    if (version != null) {
      await _loadVersion(version, request);
    }
  }

  Future<bool> _loadVersion(BibleVersion version, int request) async {
    final books = await _wait(_source.books(version), request);
    if (books == null) return false;
    state = state.withVersion(version, books);
    unawaited(_saveSettings(state.settings));
    return true;
  }

  Future<void> _loadChapter(
    BibleBook book,
    int number,
    int? verse,
    int request, {
    required LibrarySection from,
    bool isReading = true,
  }) async {
    final version = state.version;
    if (version == null) return;
    final openBefore = ref.read(workspaceProvider).opened[from];
    final chapter = await _wait(
      _source.chapter(version, book, number),
      request,
    );
    if (chapter == null) return;
    state = state.withChapter(chapter, verse);
    final isUntouched = ref.read(workspaceProvider).opened[from] == openBefore;
    ref
        .read(workspaceProvider.notifier)
        .openChapter(
          chapter.toProjectable(),
          from: from,
          isRevealed: isReading && isUntouched,
        );
  }

  Future<T?> _wait<T extends Object>(
    Future<Result<T, BibleFailure>> response,
    int request,
  ) async {
    state = state.loading();
    final result = await response;
    if (!_isCurrent(request)) return null;
    switch (result) {
      case Success(:final value):
        return value;
      case Failure(:final reason):
        state = state.failed(reason);
        return null;
    }
  }

  Future<void> _saveSettings(BibleSettings settings) async {
    try {
      await ref.read(bibleSettingsStoreProvider).save(settings);
    } on Exception {
      return;
    }
  }

  int _begin() => ++_lastRequest;

  bool _isCurrent(int request) => ref.mounted && request == _lastRequest;

  BibleBook? _bookWith(String id) =>
      state.books.where((book) => book.id == id).firstOrNull;
}
