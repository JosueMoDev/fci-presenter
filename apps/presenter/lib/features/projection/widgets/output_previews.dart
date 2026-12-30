import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/output/output_view.dart';

class OutputPreviews extends StatelessWidget {
  const new({
    required this.state,
    required this.outputs,
    this.background = OutputBackgroundStyle.purple,
    this.image,
    this.theme = const ProjectionTheme(),
    this.textSizes = const {},
    this.imageShades = const {},
    super.key,
  });

  static const double _defaultAspectRatio = 16 / 9;

  final ProjectionState state;
  final List<Output> outputs;
  final OutputBackgroundStyle background;
  final ui.Image? image;
  final ProjectionTheme theme;
  final Map<String, OutputTextSize> textSizes;
  final Map<String, ImageShade> imageShades;

  @override
  Widget build(BuildContext context) {
    if (outputs.isEmpty) return _preview(context, _defaultAspectRatio);

    return Row(
      spacing: Spacing.small,
      children: [
        for (final output in outputs)
          Expanded(
            child: Column(
              spacing: Spacing.small,
              children: [
                Expanded(
                  child: _preview(
                    context,
                    output.width / output.height,
                    textSize: textSizes[output.id],
                    imageShade: imageShades[output.id],
                  ),
                ),
                Text(output.name, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
      ],
    );
  }

  Widget _preview(
    BuildContext context,
    double aspectRatio, {
    OutputTextSize? textSize,
    ImageShade? imageShade,
  }) => Center(
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: OutputView(
        isAnimated: !MediaQuery.disableAnimationsOf(context),
        state: state,
        background: background,
        image: image,
        theme: theme,
        textSize: textSize ?? OutputTextSize.normal,
        imageShade: imageShade ?? ImageShade.full,
      ),
    ),
  );
}
