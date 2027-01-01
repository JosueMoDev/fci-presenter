import 'package:presenter/features/clock/alarm.dart';
import 'package:video_player/video_player.dart';

class PlayerAlarm implements Alarm {
  static const _sound = 'assets/sounds/buzzer.wav';
  static const _longestWait = Duration(seconds: 3);

  VideoPlayerController? _player;

  @override
  Future<void> ring() async {
    await silence();
    final player = VideoPlayerController.asset(
      _sound,
      videoPlayerOptions: VideoPlayerOptions(
        allowBackgroundPlayback: true,
        mixWithOthers: true,
      ),
    );
    _player = player;
    try {
      await player.initialize().timeout(_longestWait);
      if (_player != player) return;
      player.addListener(() => _releaseWhenDone(player));
      await player.play();
    } on Object {
      if (_player == player) await silence();
    }
  }

  @override
  Future<void> silence() async {
    final player = _player;
    _player = null;
    try {
      await player?.dispose();
    } on Object {
      return;
    }
  }

  void _releaseWhenDone(VideoPlayerController player) {
    if (_player != player) return;
    final value = player.value;
    if (value.isCompleted || value.hasError) {
      Future.microtask(silence).ignore();
    }
  }
}
