import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_background.dart';

class GeneralBackgroundSample extends ConsumerWidget {
  const new({super.key});

  static const double _maxWidth = 420;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: Spacing.medium,
    children: [
      Flexible(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Spacing.controlRadius),
              child: OutputBackground(
                style: ref.watch(outputBackgroundProvider),
                image: ref.watch(backgroundImageProvider)?.image,
              ),
            ),
          ),
        ),
      ),
      const Text(
        'La canción usa el fondo general, el que esté elegido.',
        textAlign: TextAlign.center,
      ),
    ],
  );
}
