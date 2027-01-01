import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/design_system/output_style.dart';

class OutputTextSizes {
  const new({required this.text, required this.reference});

  factory largestThatFit({
    required String text,
    required String reference,
    required Size area,
    required double screenHeight,
    String heading = '',
    ProjectionTheme theme = const ProjectionTheme(),
    OutputTextSize textSize = OutputTextSize.normal,
  }) {
    OutputTextSizes sizesFor(double textSize) => OutputTextSizes(
      text: textSize,
      reference: min(
        textSize * OutputStyle.referenceToTextRatio,
        screenHeight *
            OutputStyle.maxReferenceLineHeightFactor /
            OutputStyle.lineHeight,
      ),
    );

    final smaller = [heading, reference].where((text) => text.isNotEmpty);
    final gaps = smaller.length * screenHeight * OutputStyle.referenceGapFactor;

    bool fits(OutputTextSizes sizes) {
      final textBlock = measure(text, sizes.text, area.width, theme);
      final blocks = [
        textBlock,
        for (final text in smaller)
          measure(text, sizes.reference, area.width, theme),
      ];
      final height = blocks.fold(gaps, (sum, block) => sum + block.height);
      return blocks.every((block) => block.width <= area.width) &&
          height <= area.height;
    }

    final largest = sizesFor(
      screenHeight *
          OutputStyle.maxLineHeightFactor *
          OutputStyle.scaleOf(theme.scale) /
          OutputStyle.lineHeight,
    );
    final normal = fits(largest)
        ? largest
        : sizesFor(
            _largestThat(
              (size) => fits(sizesFor(size)),
              from: 0,
              to: largest.text,
              precision: _precision,
            ),
          );
    final resized = normal._times(textSize.factor);
    if (textSize.factor <= 1 || fits(resized)) return resized;
    return normal._times(
      _largestThat(
        (factor) => fits(normal._times(factor)),
        from: 1,
        to: textSize.factor,
        precision: _factorPrecision,
      ),
    );
  }

  static const _factorPrecision = 0.001;
  static const _precision = 0.1;

  final double text;
  final double reference;

  OutputTextSizes _times(double factor) =>
      OutputTextSizes(text: text * factor, reference: reference * factor);

  static double _largestThat(
    bool Function(double candidate) fits, {
    required double from,
    required double to,
    required double precision,
  }) {
    var fitting = from;
    var overflowing = to;
    while (overflowing - fitting > precision) {
      final candidate = (fitting + overflowing) / 2;
      if (fits(candidate)) {
        fitting = candidate;
      } else {
        overflowing = candidate;
      }
    }
    return fitting;
  }

  static Size measure(
    String text,
    double fontSize,
    double maxWidth,
    ProjectionTheme theme,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: OutputStyle.text(fontSize, theme)),
      textAlign: OutputStyle.alignOf(theme.placement),
      textDirection: TextDirection.ltr,
    )..layout();
    final longestWordWidth = painter.minIntrinsicWidth;
    painter.layout(maxWidth: maxWidth);
    final size = Size(longestWordWidth, painter.height);
    painter.dispose();
    return size;
  }
}
