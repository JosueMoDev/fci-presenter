import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

abstract class ImageRotationNotifier extends Notifier<BackgroundGroup?> {
  final _random = Random();
  List<String> _pending = const [];
  Timer? _timer;
  int _turn = 0;
  bool _isChoosing = false;

  NotifierProvider<BackgroundImageNotifier, BackgroundImage?> get imageProvider;

  @protected
  bool get isHeld;

  @protected
  bool get isChoosing => _isChoosing;

  BackgroundImageNotifier get _images => ref.read(imageProvider.notifier);

  @protected
  void cancelTurns() => _timer?.cancel();

  Future<bool> use(BackgroundGroup group) async {
    final turn = _startChoice();
    final pending = await _showNext(group, turn, pending: const []);
    if (!_isCurrent(turn)) return false;
    if (pending != null) {
      _pending = pending;
      state = group;
    }
    _isChoosing = false;
    _schedule();
    return pending != null;
  }

  Future<bool> useOnly(String name) async {
    final turn = _startChoice();
    final isShown = await _images.use(name);
    if (!_isCurrent(turn)) return false;
    if (isShown) state = null;
    _isChoosing = false;
    _schedule();
    return isShown;
  }

  @mustCallSuper
  void end() {
    _startTurn();
    _isChoosing = false;
    _pending = const [];
    state = null;
  }

  Future<void> restore(BackgroundGroup group, String shown) async {
    final turn = _startChoice();
    state = group;
    await _images.restore(shown);
    if (!_isCurrent(turn)) return;
    _isChoosing = false;
    if (ref.read(imageProvider)?.image == null) {
      return await advance();
    }
    _schedule();
  }

  void rename(Map<String, String> newNames) {
    _pending = [for (final name in _pending) newNames[name] ?? name];
    state = state?.renamed(newNames);
  }

  @protected
  void restartTurn() {
    _startTurn();
    _schedule();
  }

  @protected
  Future<void> advance() async {
    final group = state;
    if (group == null) return;
    final turn = _startTurn();
    final pending = await _showNext(
      group,
      turn,
      pending: _pending,
      shown: ref.read(imageProvider)?.name,
    );
    if (!_isCurrent(turn)) return;
    if (pending != null) _pending = pending;
    _schedule();
  }

  Future<List<String>?> _showNext(
    BackgroundGroup group,
    int turn, {
    required List<String> pending,
    String? shown,
  }) async {
    final failed = <String>{};
    var remaining = pending;
    while (_isCurrent(turn)) {
      final draw = drawImage(
        images: [
          for (final name in group.images)
            if (!failed.contains(name)) name,
        ],
        pending: remaining,
        shown: shown,
        random: _random,
      );
      final image = draw.image;
      if (image == null) return null;
      remaining = draw.pending;
      if (await _images.use(image)) return remaining;
      failed.add(image);
    }
    return null;
  }

  int _startChoice() {
    _isChoosing = true;
    return _startTurn();
  }

  int _startTurn() {
    _timer?.cancel();
    _timer = null;
    return ++_turn;
  }

  void _schedule() {
    final duration = state?.pace.duration;
    if (duration == null || isHeld) return;
    _timer = Timer(duration, () => unawaited(advance()));
  }

  bool _isCurrent(int turn) => ref.mounted && turn == _turn;
}
