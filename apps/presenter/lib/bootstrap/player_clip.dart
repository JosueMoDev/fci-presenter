import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/output/video_clip.dart';
import 'package:video_player/video_player.dart';

class PlayerClip implements VideoClip {
  new _(this._player) {
    _player.addListener(_update);
    _update();
  }

  static const _longestWait = Duration(seconds: 10);
  static const VideoMoment _start = (
    position: Duration.zero,
    duration: Duration.zero,
    isPlaying: false,
    hasEnded: false,
  );

  final VideoPlayerController _player;
  final ValueNotifier<VideoMoment> _moment = ValueNotifier(_start);

  static Future<VideoClip?> open(Uri address) async {
    final player = VideoPlayerController.networkUrl(
      address,
      videoPlayerOptions: VideoPlayerOptions(allowBackgroundPlayback: true),
    );
    try {
      await player.initialize().timeout(_longestWait);
      final value = player.value;
      if (value.size.isEmpty || value.duration <= Duration.zero) {
        throw StateError('It has no image');
      }
      return PlayerClip._(player);
    } on Object {
      player.dispose().ignore();
      return null;
    }
  }

  @override
  double get aspectRatio => _player.value.aspectRatio;

  @override
  ValueListenable<VideoMoment> get moment => _moment;

  @override
  Widget buildView() => VideoPlayer(_player);

  @override
  Future<Duration> readPosition() async =>
      await _player.position ?? _moment.value.position;

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seekTo(Duration position) => _player.seekTo(position);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setSpeed(double speed) async {
    if (_player.value.playbackSpeed != speed) {
      await _player.setPlaybackSpeed(speed);
    }
  }

  @override
  Future<void> dispose() async {
    _player.removeListener(_update);
    await _player.dispose();
    _moment.dispose();
  }

  void _update() {
    final value = _player.value;
    _moment.value = (
      position: value.position,
      duration: value.duration,
      isPlaying: value.isPlaying,
      hasEnded: value.isCompleted || value.hasError,
    );
  }
}
