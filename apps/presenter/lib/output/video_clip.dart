import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

typedef VideoMoment = ({
  Duration position,
  Duration duration,
  bool isPlaying,
  bool hasEnded,
});

typedef OpenVideo = Future<VideoClip?> Function(Uri address);

abstract interface class VideoClip {
  double get aspectRatio;

  ValueListenable<VideoMoment> get moment;

  Widget buildView();

  Future<Duration> readPosition();

  Future<void> play();

  Future<void> pause();

  Future<void> seekTo(Duration position);

  Future<void> setVolume(double volume);

  Future<void> setSpeed(double speed);

  Future<void> dispose();
}

void disposeAfterFrame(VideoClip? clip) {
  if (clip == null) return;
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => clip.dispose().ignore())
    ..scheduleFrame();
}
