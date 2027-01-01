import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/features/video/video_preview.dart';
import 'package:presenter/output/output_view.dart';

class LiveOutput extends ConsumerWidget {
  const new({required this.outputId, super.key});

  final String outputId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = watchOutput(ref, outputId);
    final shown = ref.watch(backgroundOf(state));
    return OutputView(
      state: state,
      video: watchVideo(ref),
      pictures: ref.watch(pictureCacheProvider),
      animation: watchAnimation(ref, outputId),
      background: ref.watch(outputBackgroundProvider),
      motion: shown.motion,
      image: shown.image,
      fadesImage: shown.fades,
      theme: ref.watch(settingsProvider.select((settings) => settings.theme)),
      textSize: ref.watch(
        settingsProvider.select((settings) => settings.textSizeOf(outputId)),
      ),
      imageShade: ref.watch(
        settingsProvider.select((settings) => settings.imageShadeOf(outputId)),
      ),
    );
  }
}
