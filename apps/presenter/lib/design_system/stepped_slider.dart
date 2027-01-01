import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

class SteppedSlider extends StatelessWidget {
  const new({
    required this.count,
    required this.index,
    required this.initialIndex,
    required this.labelOf,
    required this.onChanged,
    this.autofocus = false,
    super.key,
  });

  static const double height = 40;
  static const double thumbRadius = 13;
  static const double trackHeight = 6;
  static const double stopSize = 4;

  static const double _labelWidth = 60;
  static const double _labelHeight = 18;
  static const double _labelGap = 6;

  final int count;
  final int index;
  final int initialIndex;
  final String Function(int index) labelOf;
  final ValueChanged<int> onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: trackHeight,
              trackShape: const _TrackShape(),
              tickMarkShape: SliderTickMarkShape.noTickMark,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: thumbRadius,
                elevation: 2,
              ),
              overlayShape: const RoundSliderOverlayShape(
                overlayRadius: height / 2,
              ),
              showValueIndicator: ShowValueIndicator.never,
              activeTrackColor: palette.accent,
              inactiveTrackColor: palette.border,
              thumbColor: const Color(0xFFFFFFFF),
              overlayColor: palette.accent.withValues(alpha: 0.3),
            ),
            child: Slider(
              autofocus: autofocus,
              max: (count - 1).toDouble(),
              divisions: count - 1,
              value: index.toDouble(),
              semanticFormatterCallback: (value) => labelOf(value.round()),
              onChanged: (value) => onChanged(value.round()),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: thumbRadius - stopSize / 2,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var stop = 0; stop < count; stop++)
                DecoratedBox(
                  key: ValueKey('slider-stop-$stop'),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: stop == initialIndex
                        ? palette.text
                        : palette.mutedText.withValues(alpha: 0.7),
                  ),
                  child: const SizedBox.square(dimension: stopSize),
                ),
            ],
          ),
        ),
        const SizedBox(height: _labelGap),
        SizedBox(
          height: _labelHeight,
          child: LayoutBuilder(
            builder: (_, constraints) => _label(constraints.maxWidth, palette),
          ),
        ),
      ],
    );
  }

  Widget _label(double width, AppPalette palette) {
    final step = (width - thumbRadius * 2) / (count - 1);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: thumbRadius + step * index - _labelWidth / 2,
          width: _labelWidth,
          child: ExcludeSemantics(
            child: Text(
              labelOf(index),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.text,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackShape extends SliderTrackShape {
  const new();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) => Rect.fromLTWH(
    offset.dx + SteppedSlider.thumbRadius,
    offset.dy + (parentBox.size.height - SteppedSlider.trackHeight) / 2,
    parentBox.size.width - SteppedSlider.thumbRadius * 2,
    SteppedSlider.trackHeight,
  );

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    required TextDirection textDirection,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final reach = getPreferredRect(
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      offset: offset,
    );
    final track = Rect.fromLTRB(
      reach.left - SteppedSlider.thumbRadius,
      reach.top,
      reach.right + SteppedSlider.thumbRadius,
      reach.bottom,
    );
    final active = Rect.fromLTRB(
      track.left,
      track.top,
      thumbCenter.dx,
      track.bottom,
    );
    const radius = Radius.circular(SteppedSlider.trackHeight / 2);
    for (final (rect, color) in [
      (track, sliderTheme.inactiveTrackColor),
      (active, sliderTheme.activeTrackColor),
    ]) {
      if (color == null) continue;
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = color,
      );
    }
  }
}
