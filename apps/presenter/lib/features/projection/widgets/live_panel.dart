import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/widgets/output_previews.dart';
import 'package:presenter/features/projection/widgets/projection_controls.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

class LivePanel extends ConsumerWidget {
  const new({this.maxPreviewHeight = double.infinity, super.key});

  final double maxPreviewHeight;

  static const double _defaultAspectRatio = 16 / 9;
  static const double _labelHeight = 32;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projection = ref.watch(projectionProvider);
    final outputs = ref.watch(outputsProvider);
    final previewed = [
      for (final output in outputs.connected)
        if (!output.hasOperator || outputs.openIds.contains(output.id)) output,
    ];
    final isProjecting = previewed.any(
      (output) => outputs.openIds.contains(output.id),
    );
    final liveTitle = projection.liveContent?.title;

    return PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.medium,
              children: [
                Overline(
                  isProjecting ? '● En pantalla' : 'Sin salida abierta',
                  color: isProjecting
                      ? context.palette.accent
                      : context.palette.mutedText,
                ),
                LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    height: min(
                      _heightFor(previewed, constraints.maxWidth),
                      maxPreviewHeight,
                    ),
                    child: OutputPreviews(
                      state: projection,
                      outputs: previewed,
                      background: ref.watch(outputBackgroundProvider),
                      image: ref.watch(backgroundImageProvider)?.image,
                      theme: ref.watch(
                        settingsProvider.select((settings) => settings.theme),
                      ),
                      textSizes: ref.watch(
                        settingsProvider.select(
                          (settings) => settings.outputTextSizes,
                        ),
                      ),
                      imageShades: ref.watch(
                        settingsProvider.select(
                          (settings) => settings.outputImageShades,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  liveTitle == null ? 'Nada en vivo' : 'En vivo: $liveTitle',
                ),
              ],
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(Spacing.medium),
            child: ProjectionControls(),
          ),
        ],
      ),
    );
  }

  double _heightFor(List<Output> outputs, double width) {
    if (outputs.isEmpty) return width / _defaultAspectRatio;
    final gaps = Spacing.small * (outputs.length - 1);
    final previewWidth = (width - gaps) / outputs.length;
    final tallest = outputs
        .map((output) => previewWidth * output.height / output.width)
        .reduce(max);
    return tallest + _labelHeight;
  }
}
