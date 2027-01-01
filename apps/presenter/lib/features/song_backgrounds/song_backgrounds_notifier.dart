import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/songs/song_providers.dart';

typedef SongBackgrounds = Map<String, SongBackground>;

final NotifierProvider<SongBackgroundsNotifier, SongBackgrounds>
songBackgroundsProvider = NotifierProvider(SongBackgroundsNotifier.new);

class SongBackgroundsNotifier extends Notifier<SongBackgrounds> {
  final Set<String> _changed = {};

  @override
  SongBackgrounds build() {
    unawaited(Future.microtask(_load));
    return const {};
  }

  Future<bool> choose(String songId, SongBackground? background) async {
    if (!await _save({songId: background})) return false;
    _changed.add(songId);
    state = {
      for (final MapEntry(key: id, value: kept) in state.entries)
        if (id != songId) id: kept,
      songId: ?background,
    };
    return true;
  }

  Future<void> rename(Map<String, String> newNames) async {
    final renamed = {
      for (final MapEntry(key: id, value: background) in state.entries)
        id: background.renamed(newNames),
    };
    state = renamed;
    await _save(renamed);
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(songRepositoryProvider).backgrounds();
      if (!ref.mounted) return;
      state = {
        for (final MapEntry(key: id, value: background) in saved.entries)
          if (!_changed.contains(id)) id: background,
        ...state,
      };
    } on Exception {
      return;
    }
  }

  Future<bool> _save(Map<String, SongBackground?> backgrounds) async {
    try {
      await ref.read(songRepositoryProvider).saveBackgrounds(backgrounds);
      return ref.mounted;
    } on Exception {
      return false;
    }
  }
}
