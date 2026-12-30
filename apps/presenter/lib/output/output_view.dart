import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/text_scrim.dart';

class OutputView extends StatelessWidget {
  const new({
    required this.state,
    this.background = OutputBackgroundStyle.purple,
    this.image,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.imageShade = ImageShade.full,
    super.key,
  });

  final ProjectionState state;
  final OutputBackgroundStyle background;
  final ui.Image? image;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final ImageShade imageShade;

  @override
  Widget build(BuildContext context) => switch (state.mode) {
    ProjectionMode.black => const ColoredBox(
      color: OutputStyle.black,
      child: SizedBox.expand(),
    ),
    ProjectionMode.textHidden => OutputBackground(
      style: background,
      image: image,
    ),
    ProjectionMode.normal => Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        OutputBackground(style: background, image: image),
        if (state.liveFragment case final fragment?) ...[
          if (image != null) TextScrim(shade: imageShade),
          OutputText(fragment: fragment, theme: theme, textSize: textSize),
        ],
      ],
    ),
  };
}
