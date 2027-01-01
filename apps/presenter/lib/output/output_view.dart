import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_animation.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_card.dart';
import 'package:presenter/output/output_clock.dart';
import 'package:presenter/output/output_motion.dart';
import 'package:presenter/output/output_picture.dart';
import 'package:presenter/output/output_points.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/output_visitors.dart';
import 'package:presenter/output/picture_cache.dart';
import 'package:presenter/output/ready_picture.dart';
import 'package:presenter/output/text_scrim.dart';

class OutputView extends StatelessWidget {
  const new({
    required this.state,
    this.background = OutputBackgroundStyle.purple,
    this.image,
    this.fadesImage = false,
    this.motion,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.imageShade = ImageShade.full,
    this.isAnimated = true,
    this.pictures,
    this.video,
    this.animation,
    super.key,
  });

  final ProjectionState state;
  final OutputBackgroundStyle background;
  final ui.Image? image;
  final bool fadesImage;
  final MotionBackground? motion;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final ImageShade imageShade;
  final bool isAnimated;
  final PictureCache? pictures;
  final Widget? video;
  final OccasionAnimation? animation;

  @override
  Widget build(BuildContext context) =>
      ReadyPicture(state: state, pictures: pictures, builder: _draw);

  Widget _draw(ProjectionState state, ui.Image? picture) {
    if (state.mode == ProjectionMode.black) {
      return const ColoredBox(
        color: OutputStyle.black,
        child: SizedBox.expand(),
      );
    }
    final fragment = state.mode == ProjectionMode.normal
        ? state.liveFragment
        : null;
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        ..._backdrop(fragment, picture),
        if (animation case final animation? when !_isObstructed(fragment))
          OutputAnimation(
            key: const ValueKey('output-animation'),
            animation: animation,
            isAnimated: isAnimated,
          ),
        ..._words(fragment),
      ],
    );
  }

  ProjectionTheme get _textTheme =>
      animation == null ? theme : theme.copyWith(hasShadow: true);

  bool _hasText(Fragment? fragment) =>
      fragment != null &&
      fragment.picture == null &&
      fragment.video == null &&
      fragment.layout != FragmentLayout.lowerCard;

  bool _isObstructed(Fragment? fragment) =>
      fragment?.video != null || fragment?.picture?.page != null;

  Widget? _covering(Fragment? fragment, ui.Image? picture) {
    if (fragment?.video != null) return video;
    return fragment?.picture == null || picture == null
        ? null
        : OutputPicture(picture: picture);
  }

  List<Widget> _backdrop(Fragment? fragment, ui.Image? picture) {
    if (_covering(fragment, picture) case final covering?) return [covering];
    return [
      OutputBackground(
        key: const ValueKey('output-background'),
        style: background,
        image: image,
        fadesImage: fadesImage,
      ),
      if (image != null && _hasText(fragment)) TextScrim(shade: imageShade),
      if (motion case final motion?)
        OutputMotion(
          key: const ValueKey('output-motion'),
          motion: motion.motion,
          tempo: motion.tempo,
          style: background,
          isOverImage: image != null,
          isAnimated: isAnimated,
        ),
    ];
  }

  List<Widget> _words(Fragment? fragment) {
    if (fragment == null ||
        fragment.picture != null ||
        fragment.video != null) {
      return const [];
    }
    if (fragment.points case final slide?) {
      return [OutputPoints(slide: slide, textSize: textSize)];
    }
    return switch (fragment.layout) {
      FragmentLayout.lowerCard => [
        OutputCard(
          key: ValueKey(fragment),
          fragment: fragment,
          textSize: textSize,
          isAnimated: isAnimated,
        ),
      ],
      FragmentLayout.clock || FragmentLayout.clockEnding => [
        OutputClock(
          fragment: fragment,
          theme: _textTheme,
          textSize: textSize,
          isShaded: motion != null,
        ),
      ],
      FragmentLayout.visitors => [
        OutputVisitors(
          key: ValueKey(fragment),
          fragment: fragment,
          theme: _textTheme,
          textSize: textSize,
          isShaded: motion != null,
          isAnimated: isAnimated,
        ),
      ],
      _ => [
        OutputText(
          fragment: fragment,
          theme: _textTheme,
          textSize: textSize,
          isShaded: motion != null,
        ),
      ],
    };
  }
}
