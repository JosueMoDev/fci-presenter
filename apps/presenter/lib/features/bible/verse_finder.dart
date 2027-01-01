import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

class VerseFinder extends ChangeNotifier {
  new(this._source);

  final BibleProvider _source;
  BibleMatches _matches = const BibleMatches();
  int? _marked;
  int _lastRequest = 0;
  bool _isSearching = false;
  bool _isDisposed = false;
  Future<void> _settled = Future.value();

  BibleMatches get matches => _matches;

  int? get marked => _marked;

  VerseMatch? get markedMatch => switch (_marked) {
    final marked? => _matches.shown.elementAtOrNull(marked),
    null => null,
  };

  bool get isSearching => _isSearching;

  Future<void> get settled => _settled;

  void find(BibleVersion version, String words, {required bool marksFirst}) {
    _isSearching = true;
    _marked = null;
    _settled = _find(version, words, ++_lastRequest, marksFirst: marksFirst);
    notifyListeners();
  }

  void clear() {
    _lastRequest++;
    _isSearching = false;
    _marked = null;
    _matches = const BibleMatches();
    notifyListeners();
  }

  void mark(int index) {
    _marked = index;
    notifyListeners();
  }

  void moveMark(int step) {
    final count = _matches.shown.length;
    if (count == 0 || _isSearching) return;
    final marked = _marked;
    mark(
      marked == null
          ? (step > 0 ? 0 : count - 1)
          : (marked + step).clamp(0, count - 1),
    );
  }

  Future<void> _find(
    BibleVersion version,
    String words,
    int request, {
    required bool marksFirst,
  }) async {
    final result = await _source.search(version, words);
    if (_isDisposed || request != _lastRequest) return;
    _isSearching = false;
    _matches = switch (result) {
      Success(:final value) => value,
      Failure() => const BibleMatches(),
    };
    _marked = marksFirst && _matches.shown.isNotEmpty ? 0 : null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
