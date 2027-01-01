import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/features/video/video_preview.dart';
import 'package:presenter/output/output_view.dart';

class OutputStage extends StatelessWidget {
  const new({required this.output, required this.isProjecting, super.key});

  static const double _aspectRatio = 16 / 9;
  static const _dim = Color(0x99000000);

  final Output output;
  final bool isProjecting;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _aspectRatio,
    child: ColoredBox(
      color: OutputStyle.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: output.width / output.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: _Preview(outputId: output.id)),
              if (!isProjecting)
                ColoredBox(
                  key: ValueKey('output-dim-${output.id}'),
                  color: _dim,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Preview extends ConsumerWidget {
  const new({required this.outputId});

  final String outputId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = watchOutput(ref, outputId);
    final shown = ref.watch(backgroundOf(state));
    return OutputView(
      isAnimated:
          ref.watch(movesPreviewsProvider) &&
          !MediaQuery.disableAnimationsOf(context),
      state: state,
      video: watchVideo(ref),
      pictures: ref.watch(pictureCacheProvider),
      animation: watchAnimation(ref, outputId),
      background: ref.watch(outputBackgroundProvider),
      motion: shown.motion,
      image: shown.image,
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
