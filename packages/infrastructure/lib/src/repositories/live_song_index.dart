import 'dart:async';

import 'package:core/core.dart';

class LiveSongIndex {
  new(this._readSongs);

  final Future<List<Song>> Function() _readSongs;
  final _changes = StreamController<SongIndex>.broadcast();
  SongIndex? _latest;
  Future<void>? _pending;
  bool _isUsed = false;

  Stream<SongIndex> watch() => Stream.multi((listener) {
    if (_latest case final latest?) listener.add(latest);
    final changes = _changes.stream.listen(
      listener.add,
      onError: listener.addError,
    );
    listener.onCancel = changes.cancel;
    _isUsed = true;
    if (_latest == null && _pending == null) unawaited(refresh());
  });

  Future<void> refreshIfUsed() async {
    if (_isUsed) await refresh();
  }

  Future<void> refresh() {
    final previous = _pending ?? Future<void>.value();
    late final Future<void> next;
    next = previous.then((_) => _load()).whenComplete(() {
      if (identical(_pending, next)) _pending = null;
    });
    return _pending = next;
  }

  Future<void> _load() async {
    try {
      final songs = await _readSongs();
      final index = await (_latest ?? SongIndex.empty).updated(songs);
      _latest = index;
      _changes.add(index);
    } on Object catch (error, stack) {
      _latest = null;
      _changes.addError(error, stack);
    }
  }
}
