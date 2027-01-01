import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/bible_state.dart';
import 'package:presenter/features/bible/verse_focus_notifier.dart';
import 'package:presenter/features/bible/verse_range.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

final NotifierProvider<BibleNotifier, BibleState> bibleProvider =
    NotifierProvider(BibleNotifier.new);

class BibleNotifier extends Notifier<BibleState> {
  static const _firstBookId = 'GEN';

  int _lastRequest = 0;
  late Future<void> _ready;

  Future<void> get ready => _ready;

  VerseFocusNotifier get _focus => ref.read(verseFocusProvider.notifier);

  BibleProvider get _source => ref.read(bibleSourceProvider);

  @override
  BibleState build() {
    _ready = Future.microtask(_start);
    return const BibleState(isLoading: true);
  }

  Future<void> reload() =>
      _ready = state.chapter == null ? _start() : _reopen();

  void showChapter() {
    final chapter = state.chapter;
    if (chapter == null) return;
    ref.read(openContentProvider.notifier).open(chapter.toProjectable());
  }

  Future<bool> useVersion(BibleVersion version) async {
    final isReading =
        ref.read(openContentProvider)?.origin.module == BibleChapter.module;
    final range = state.chapter?.liveRangeIn(
      ref.read(projectionProvider).liveContent,
    );
    final isOpen = await _reopen(version);
    return !isOpen || !isReading || _refreshLive(range);
  }

  Future<void> readIn(String versionId) async {
    final version = state.versions
        .where((version) => version.id == versionId)
        .firstOrNull;
    if (version != null) await _reopen(version, LibrarySection.bible);
  }

  Future<void> openChapter(BibleBook book, int number, {int? verse}) =>
      _openReady(
        book,
        number,
        verse == null ? null : (first: verse, last: verse),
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
    await _openReady(
      book,
      id.chapter,
      (first: id.verse, last: id.lastVerse),
      next,
      from: from,
      passage: id,
    );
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

  Future<void> returnToStart() async {
    _focus.clear();
    final isReading =
        ref.read(workspaceProvider).opened[LibrarySection.bible] != null;
    if (await _openFirstChapter(_begin(), isReading: isReading)) {
      state = state.reopened();
    }
  }

  void select(int verse) {
    final part = state.chapter?.verseWith(verse);
    if (part == null) return;
    state = state.withSelected((first: part.verse, last: part.lastVerse));
  }

  void project(int verse) {
    final range = _rangeWith(verse);
    final content = range == null
        ? state.chapter?.toProjectable()
        : state.chapter?.passageContent(range);
    final fragment = content?.fragments
        .where((part) => part.id == BibleChapter.fragmentId(verse))
        .firstOrNull;
    if (content == null || fragment == null) return;
    if (range == null) select(verse);
    _focus.clear();
    ref.read(projectionProvider.notifier).project(content, fragment);
  }

  void projectFocused({int step = 0}) {
    final before = ref.read(verseFocusProvider);
    if (before == null) return;
    final range = _rangeWith(before);
    if (step != 0) moveFocus(step);
    final focused = ref.read(verseFocusProvider);
    if (focused == null) return;
    final leavesRange = range != null && !range.covers(focused);
    final part = state.chapter?.verseWith(leavesRange ? before : focused);
    if (part != null) project(part.verse);
  }

  VerseId? get _openedRange {
    final passage = state.passage;
    return passage != null && (state.chapter?.hasSeveral(passage) ?? false)
        ? passage
        : null;
  }

  VerseId? _rangeWith(int verse) {
    final ranges = [_liveRange, _openedRange].nonNulls;
    return ranges.where((range) => range.covers(verse)).firstOrNull;
  }

  VerseId? get _liveRange {
    final chapter = state.chapter;
    final live = ref.read(projectionProvider).liveContent;
    return live?.origin == chapter?.toProjectable().origin
        ? chapter?.liveRangeIn(live)
        : null;
  }

  bool releaseRange() {
    final liveRange = _liveRange;
    final range = liveRange ?? _openedRange;
    if (range == null) return false;
    if (liveRange != null) _refreshLive(null);
    select(ref.read(verseFocusProvider) ?? _liveVerse ?? range.verse);
    return true;
  }

  void moveFocus(int step) {
    final verses = state.chapter?.verses ?? const [];
    if (verses.isEmpty) return;
    final origin = ref.read(verseFocusProvider) ?? _liveVerse;
    final index = origin == null
        ? -1
        : verses.indexWhere((part) => part.covers(origin));
    final next = index < 0 ? 0 : (index + step).clamp(0, verses.length - 1);
    _focus.focus(verses[next]);
  }

  int? get _liveVerse {
    final ProjectionState(:liveContent, :liveFragment) = ref.read(
      projectionProvider,
    );
    final isHere =
        liveContent != null &&
        (state.chapter?.isSameReadingAs(liveContent.origin) ?? false);
    return isHere && liveFragment != null
        ? BibleChapter.verseOf(liveFragment)
        : null;
  }

  Future<void> _openReady(
    BibleBook book,
    int number,
    VerseSelection? selection,
    int request, {
    required LibrarySection from,
    VerseId? passage,
  }) async {
    _focus.clear();
    final isOpen = await _loadChapter(
      book,
      number,
      selection,
      request,
      from: from,
      passage: passage,
    );
    if (isOpen) {
      _focusOpened(selection?.first);
    }
  }

  void _focusOpened(int? requested) {
    final chapter = state.chapter;
    final live = _liveVerse;
    if (chapter == null || (requested == null && live != null)) return;
    final part = requested == null
        ? chapter.verses.firstOrNull
        : chapter.verseWith(requested) ?? chapter.verses.firstOrNull;
    if (part == null || (live != null && part.covers(live))) return;
    _focus.focus(part);
  }

  Future<void> _start() async {
    final request = _begin();
    await ref.read(settingsProvider.notifier).ready;
    if (!_isCurrent(request)) return;
    final versions = await _wait(_source.versions(), request);
    if (versions == null) return;
    state = state.loaded(versions);
    for (final version in _defaultFirst(versions)) {
      if (await _loadVersion(version, request) &&
          await _openFirstChapter(request)) {
        return;
      }
      if (!_isCurrent(request)) return;
    }
  }

  List<BibleVersion> _defaultFirst(List<BibleVersion> versions) {
    final preferred = {
      ref.read(settingsProvider).versionId,
      BibleVersion.defaultId,
    };
    return [
      for (final id in preferred)
        ...versions.where((version) => version.id == id),
      ...versions.where((version) => !preferred.contains(version.id)),
    ];
  }

  Future<bool> _openFirstChapter(int request, {bool isReading = true}) async {
    final book = _bookWith(_firstBookId);
    return book != null &&
        await _loadChapter(
          book,
          1,
          null,
          request,
          from: LibrarySection.bible,
          isReading: isReading,
        );
  }

  Future<bool> _reopen([BibleVersion? other, LibrarySection? section]) async {
    final version = other ?? state.version;
    if (version == null) return false;
    final request = _begin();
    final workspace = ref.read(workspaceProvider);
    final from = section ?? workspace.section;
    if (!await _loadVersion(version, request)) return false;
    final shown = state.chapter;
    final book = shown == null ? null : _bookWith(shown.book.id);
    if (shown == null || book == null) return false;
    return await _loadChapter(
      book,
      shown.number,
      state.selection,
      request,
      from: from,
      passage: state.passage,
      isReading: workspace.opened[from]?.origin.module == BibleChapter.module,
    );
  }

  bool _refreshLive(VerseId? range) {
    final chapter = state.chapter;
    final live = ref.read(projectionProvider);
    final content = live.liveContent;
    final fragment = live.liveFragment;
    if (chapter == null || content == null || fragment == null) return true;
    if (!chapter.isSameReadingAs(content.origin)) return true;

    final verse = BibleChapter.verseOf(fragment);
    final found = verse == null ? null : chapter.verseWith(verse);
    if (found == null) return false;
    ref
        .read(projectionProvider.notifier)
        .replace(
          range == null
              ? chapter.toProjectable()
              : chapter.passageContent(range),
          BibleChapter.fragmentId(found.verse),
        );
    return true;
  }

  Future<bool> _loadVersion(BibleVersion version, int request) async {
    final books = await _wait(_source.books(version), request);
    if (books == null) return false;
    state = state.withVersion(version, books);
    return true;
  }

  Future<bool> _loadChapter(
    BibleBook book,
    int number,
    VerseSelection? selection,
    int request, {
    required LibrarySection from,
    bool isReading = true,
    VerseId? passage,
  }) async {
    final version = state.version;
    if (version == null) return false;
    final openBefore = ref.read(workspaceProvider).opened[from];
    final chapter = await _wait(
      _source.chapter(version, book, number),
      request,
    );
    if (chapter == null) return false;
    state = state.withChapter(chapter, selection, passage: passage);
    final isUntouched = ref.read(workspaceProvider).opened[from] == openBefore;
    ref
        .read(workspaceProvider.notifier)
        .openChapter(
          chapter.toProjectable(),
          from: from,
          isRevealed: isReading && isUntouched,
        );
    return true;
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

  int _begin() => ++_lastRequest;

  bool _isCurrent(int request) => ref.mounted && request == _lastRequest;

  BibleBook? _bookWith(String id) =>
      state.books.where((book) => book.id == id).firstOrNull;
}
