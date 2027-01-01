import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/largest_that.dart';
import 'package:presenter/output/styled_span.dart';

class PointsLayout {
  const new({required this.slide, required this.fontSize});

  factory largestThatFit(
    PointsSlide slide,
    Size area, {
    required double unit,
    required OutputTextSize textSize,
  }) {
    PointsLayout layoutOf(double fontSize) =>
        PointsLayout(slide: slide, fontSize: fontSize);

    final isAlone = slide.mode == PointsMode.oneByOne;
    final largest = largestThat(
      (size) => layoutOf(size)._fits(area),
      wanted: unit * (isAlone ? _aloneFactor : _listFactor) * textSize.factor,
    );
    if (isAlone) return layoutOf(largest);
    final unbroken = largestThat(
      (size) => layoutOf(size)._isUnbroken(area),
      wanted: largest,
    );
    return layoutOf(unbroken >= largest * _leastUnbroken ? unbroken : largest);
  }

  static const double _aloneFactor = 0.086;
  static const double _listFactor = 0.06;
  static const double _leastUnbroken = 0.85;
  static const double _subpointFactor = 0.72;
  static const double _gapFactor = 0.32;
  static const double _lineHeight = 1.2;
  static const double _pastOpacity = 0.5;

  final PointsSlide slide;
  final double fontSize;

  double get gap => fontSize * _gapFactor;

  double get numberWidth => slide.points
      .map((point) => _measure(numberOf(point), double.infinity).width)
      .fold(0, max);

  TextSpan numberOf(SlidePoint point) => TextSpan(
    text: '${point.number}',
    style: _style(
      point,
      fontSize,
      FontWeight.w600,
    ).copyWith(color: _shown(OutputStyle.warmLine, point)),
  );

  TextSpan textOf(SlidePoint point) =>
      _spanOf(point, point.text, fontSize, FontWeight.w600);

  List<TextSpan> subpointsOf(SlidePoint point) => [
    for (final subpoint in point.subpoints)
      _spanOf(point, subpoint, fontSize * _subpointFactor, FontWeight.w400),
  ];

  TextSpan _spanOf(
    SlidePoint point,
    StyledText text,
    double size,
    FontWeight weight,
  ) => styledSpan(
    text,
    _style(point, size, weight),
    highlight: _shown(OutputStyle.warmLine, point),
  );

  TextStyle _style(SlidePoint point, double size, FontWeight weight) =>
      TextStyle(
        inherit: false,
        color: _shown(const Color(0xFFFFFFFF), point),
        fontFamily: AppTheme.family,
        fontSize: size,
        fontWeight: weight,
        height: _lineHeight,
        textBaseline: TextBaseline.alphabetic,
      );

  Color _shown(Color color, SlidePoint point) =>
      point.isPast ? color.withValues(alpha: _pastOpacity) : color;

  Iterable<TextSpan> get _texts =>
      slide.points.expand((point) => [textOf(point), ...subpointsOf(point)]);

  bool _fits(Size area) {
    final width = area.width - numberWidth - gap;
    if (width <= 0) return false;
    final texts = _texts.toList();
    var height = gap * max(0, texts.length - 1);
    for (final text in texts) {
      final size = _measure(text, width);
      if (size.width > width) return false;
      height += size.height;
    }
    return height <= area.height;
  }

  bool _isUnbroken(Size area) {
    final width = area.width - numberWidth - gap;
    return _texts.every(
      (text) => _measure(text, double.infinity).lineWidth <= width,
    );
  }

  static ({double width, double height, double lineWidth}) _measure(
    TextSpan text,
    double maxWidth,
  ) {
    final painter = TextPainter(text: text, textDirection: TextDirection.ltr)
      ..layout();
    final lineWidth = painter.width;
    final longestWord = painter.minIntrinsicWidth;
    painter.layout(maxWidth: maxWidth);
    final measure = (
      width: maxWidth.isFinite ? longestWord : lineWidth,
      height: painter.height,
      lineWidth: lineWidth,
    );
    painter.dispose();
    return measure;
  }
}
