import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/features/video/widgets/video_stand_in.dart';
import 'package:presenter/output/output_video.dart';

final Provider<bool> canRepeatVideoProvider = Provider((_) => true);

Widget? watchVideo(WidgetRef ref) {
  final clip = ref.watch(videoProvider.select((video) => video.clip));
  if (clip == null) return null;
  return ref.watch(canRepeatVideoProvider)
      ? OutputVideo(clip: clip)
      : const VideoStandIn();
}
