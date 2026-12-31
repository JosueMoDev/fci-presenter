import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_card.dart';
import 'package:presenter/output/output_clock.dart';
import 'package:presenter/output/output_confetti.dart';
import 'package:presenter/output/output_picture.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/picture_cache.dart';
import 'package:presenter/output/ready_picture.dart';
import 'package:presenter/output/text_scrim.dart';

class OutputView extends StatelessWidget {
  const new({
    required this.state,
    this.background = OutputBackgroundStyle.purple,
    this.image,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.imageShade = ImageShade.full,
    this.isAnimated = true,
    this.pictures,
    this.video,
    super.key,
  });

  final ProjectionState state;
  final OutputBackgroundStyle background;
  final ui.Image? image;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final ImageShade imageShade;
  final bool isAnimated;
  final PictureCache? pictures;
  final Widget? video;

  @override
  Widget build(BuildContext context) =>
      ReadyPicture(state: state, pictures: pictures, builder: _draw);

  Widget _draw(ProjectionState state, ui.Image? picture) =>
      switch (state.mode) {
        ProjectionMode.black => const ColoredBox(
          color: OutputStyle.black,
          child: SizedBox.expand(),
        ),
        ProjectionMode.textHidden => OutputBackground(
          style: background,
          image: image,
        ),
        ProjectionMode.normal when state.liveFragment?.video != null =>
          video ?? OutputBackground(style: background, image: image),
        ProjectionMode.normal when picture != null => OutputPicture(
          picture: picture,
        ),
        ProjectionMode.normal => Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            OutputBackground(style: background, image: image),
            if (state.liveContent?.animation == OccasionAnimation.confetti)
              OutputConfetti(isAnimated: isAnimated),
            if (state.liveFragment case final fragment?
                when fragment.layout == FragmentLayout.lowerCard)
              OutputCard(
                key: ValueKey(fragment),
                fragment: fragment,
                textSize: textSize,
                isAnimated: isAnimated,
              )
            else if (state.liveFragment case final fragment?
                when fragment.layout == FragmentLayout.clock ||
                    fragment.layout == FragmentLayout.clockEnding) ...[
              if (image != null) TextScrim(shade: imageShade),
              OutputClock(fragment: fragment, theme: theme, textSize: textSize),
            ] else if (state.liveFragment case final fragment?
                when fragment.picture == null) ...[
              if (image != null) TextScrim(shade: imageShade),
              OutputText(fragment: fragment, theme: theme, textSize: textSize),
            ],
          ],
        ),
      };
}
