import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/animations/animation_style.dart';
import 'package:presenter/output/output_animation.dart';
import 'package:presenter/output/output_background.dart';

class AnimationOption extends StatefulWidget {
  new({required this.animation, required this.isChosen, required this.onChoose})
    : super(key: ValueKey('animation-${animation.name}'));

  final OccasionAnimation animation;
  final bool isChosen;
  final VoidCallback onChoose;

  @override
  State<AnimationOption> createState() => _AnimationOptionState();
}

class _AnimationOptionState extends State<AnimationOption> {
  static const double _checkSize = 20;

  @override
  void didUpdateWidget(AnimationOption old) {
    super.didUpdateWidget(old);
    if (widget.isChosen && !old.isChosen) {
      Scrollable.ensureVisible(context, alignment: 0.5);
    }
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: widget.isChosen,
      inMutuallyExclusiveGroup: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: widget.isChosen
              ? context.palette.accentSurface
              : context.palette.raised,
          foregroundColor: context.palette.text,
          side: BorderSide(
            color: widget.isChosen
                ? context.palette.accent
                : context.palette.border,
            width: 2,
          ),
        ),
        onPressed: widget.onChoose,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Sample(animation: widget.animation, isChosen: widget.isChosen),
            _caption(context),
          ],
        ),
      ),
    ),
  );

  Widget _caption(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.animation.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                widget.animation.occasion,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: context.palette.mutedText,
                ),
              ),
            ],
          ),
        ),
        if (widget.isChosen)
          LineIcon(
            LineIcons.check,
            size: _checkSize,
            color: context.palette.accent,
          ),
      ],
    ),
  );
}

class _Sample extends ConsumerWidget {
  const new({required this.animation, required this.isChosen});

  static const double _aspectRatio = 2;
  static const double _zoom = 1.4;

  final OccasionAnimation animation;
  final bool isChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ClipRRect(
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(Spacing.controlRadius),
    ),
    child: AspectRatio(
      aspectRatio: _aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          OutputBackground(
            style: ref.watch(outputBackgroundProvider),
            image: ref.watch(backgroundImageProvider)?.image,
          ),
          OutputAnimation(
            animation: animation,
            isAnimated:
                (isChosen || ref.watch(movesPreviewsProvider)) &&
                !MediaQuery.disableAnimationsOf(context),
            startsFull: true,
            zoom: _zoom,
          ),
        ],
      ),
    ),
  );
}
