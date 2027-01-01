import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/assets/image_gallery_notifier.dart';
import 'package:presenter/features/assets/widgets/stored_image_source.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_motion.dart';

class MotionBackdrop extends ConsumerWidget {
  const new({
    required this.motion,
    required this.tempo,
    required this.isAnimated,
    this.imageName,
    super.key,
  });

  static const int _sampleWidth = 440;

  final BackgroundMotion motion;
  final Tempo tempo;
  final bool isAnimated;
  final String? imageName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(outputBackgroundProvider);
    final general = ref.watch(backgroundImageProvider)?.image;
    final own = imageName == null
        ? null
        : ref
              .watch(imageGalleryProvider)
              .value
              ?.where((image) => image.name == imageName)
              .firstOrNull;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (own != null)
          Image(
            image: ResizeImage(imageSourceOf(own), width: _sampleWidth),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => OutputBackground(style: style),
          )
        else if (general != null)
          OutputBackground(style: style, image: general),
        OutputMotion(
          motion: motion,
          tempo: tempo,
          style: style,
          isOverImage: own != null || general != null,
          isAnimated: isAnimated,
        ),
      ],
    );
  }
}
