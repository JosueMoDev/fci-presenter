import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/output/video_beat.dart';
import 'package:presenter/output/video_clip.dart';

final NotifierProvider<VideoBeatNotifier, VideoBeat?> videoBeatProvider =
    NotifierProvider(VideoBeatNotifier.new);

class VideoBeatNotifier extends Notifier<VideoBeat?> {
  static const _interval = Duration(milliseconds: 250);

  @override
  VideoBeat? build() {
    final clip = ref.watch(videoProvider.select((video) => video.clip));
    final file = ref.read(videoProvider).file;
    if (clip == null || file == null) return null;

    var wasPlaying = false;
    void read() => unawaited(_read(clip, file));
    void onMoment() {
      final isPlaying = clip.moment.value.isPlaying;
      if (isPlaying == wasPlaying) return;
      wasPlaying = isPlaying;
      read();
    }

    final timer = Timer.periodic(_interval, (_) => read());
    clip.moment.addListener(onMoment);
    ref.onDispose(() {
      timer.cancel();
      clip.moment.removeListener(onMoment);
    });
    return VideoBeat(file: file);
  }

  Future<void> _read(VideoClip clip, String file) async {
    final position = await clip.readPosition();
    if (!ref.mounted || ref.read(videoProvider).clip != clip) return;
    state = VideoBeat(
      file: file,
      position: position,
      playingSince: clip.moment.value.isPlaying ? DateTime.now() : null,
    );
  }
}
