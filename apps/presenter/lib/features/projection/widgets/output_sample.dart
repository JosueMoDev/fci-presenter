import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/settings/widgets/theme_sample.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/features/video/video_preview.dart';
import 'package:presenter/output/output_view.dart';

class OutputSample extends ConsumerWidget {
  const new({required this.output, this.textSize, this.imageShade, super.key});

  static const double _maxHeight = 320;

  final Output output;
  final OutputTextSize? textSize;
  final ImageShade? imageShade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(projectionProvider);
    final settings = ref.watch(settingsProvider);
    final shown = ref.watch(backgroundOf(live));
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: _maxHeight),
      child: Center(
        heightFactor: 1,
        child: AspectRatio(
          aspectRatio: output.width / output.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Spacing.small),
            child: OutputView(
              isAnimated: !MediaQuery.disableAnimationsOf(context),
              state: live.liveFragment == null
                  ? ThemeSample.verse
                  : live.copyWith(mode: ProjectionMode.normal),
              video: watchVideo(ref),
              pictures: ref.watch(pictureCacheProvider),
              background: ref.watch(outputBackgroundProvider),
              motion: shown.motion,
              image: shown.image,
              theme: settings.theme,
              textSize: textSize ?? settings.textSizeOf(output.id),
              imageShade: imageShade ?? settings.imageShadeOf(output.id),
            ),
          ),
        ),
      ),
    );
  }
}
