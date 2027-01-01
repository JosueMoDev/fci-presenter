import 'package:flutter/foundation.dart';
import 'package:presenter/output/video_beat.dart';
import 'package:presenter/output/video_clip.dart';

class VideoFollower {
  new({required this._open, this._now = DateTime.now});

  static const _tooFar = Duration(milliseconds: 300);
  static const _noticeable = Duration(milliseconds: 25);
  static const double _slower = 0.95;
  static const double _faster = 1.05;

  final Future<VideoClip?> Function(String file) _open;
  final DateTime Function() _now;
  final ValueNotifier<VideoClip?> _clip = ValueNotifier(null);
  VideoBeat? _beat;
  String? _file;
  bool _isAdjusting = false;
  bool _isDisposed = false;

  ValueListenable<VideoClip?> get clip => _clip;

  Future<void> follow(VideoBeat? beat) async {
    _beat = beat;
    if (beat?.file != _file) await _change(beat?.file);
    if (_isAdjusting) return;
    _isAdjusting = true;
    try {
      await _catchUp();
    } finally {
      _isAdjusting = false;
    }
  }

  void dispose() {
    _isDisposed = true;
    disposeAfterFrame(_clip.value);
    _clip.dispose();
  }

  Future<void> _change(String? file) async {
    _file = file;
    final previous = _clip.value;
    _clip.value = null;
    disposeAfterFrame(previous);
    if (file == null) return;
    final next = await _open(file);
    if (_isDisposed || _file != file) {
      disposeAfterFrame(next);
      return;
    }
    await next?.setVolume(0);
    if (_isDisposed || _file != file) {
      disposeAfterFrame(next);
      return;
    }
    _clip.value = next;
  }

  Future<void> _catchUp() async {
    VideoBeat? done;
    while (!_isDisposed) {
      final beat = _beat;
      final clip = _clip.value;
      if (clip == null || beat == null || beat == done) return;
      if (beat.file != _file) return;
      done = beat;
      await _adjust(clip, beat);
    }
  }

  Future<void> _adjust(VideoClip clip, VideoBeat beat) async {
    final moment = clip.moment.value;
    final isAtTheEnd =
        moment.hasEnded && beat.positionAt(_now()) + _tooFar >= moment.duration;
    if (isAtTheEnd) return;
    if (beat.isPlaying != moment.isPlaying) {
      await (beat.isPlaying ? clip.play() : clip.pause());
    }
    final own = await clip.readPosition();
    final target = beat.positionAt(_now());
    final drift = own - target;
    if (drift.abs() > _tooFar || (!beat.isPlaying && drift != Duration.zero)) {
      await clip.seekTo(target);
      return;
    }
    await clip.setSpeed(
      drift.abs() < _noticeable
          ? 1
          : drift.isNegative
          ? _faster
          : _slower,
    );
  }
}
