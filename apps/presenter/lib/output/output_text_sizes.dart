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
    ProjectionTheme theme = const ProjectionTheme(),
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

    final gap = reference.isEmpty
        ? 0.0
        : screenHeight * OutputStyle.referenceGapFactor;

    bool fits(OutputTextSizes sizes) {
      final textBlock = _measure(text, sizes.text, area.width, theme);
      final referenceBlock = reference.isEmpty
          ? Size.zero
          : _measure(reference, sizes.reference, area.width, theme);
      return max(textBlock.width, referenceBlock.width) <= area.width &&
          textBlock.height + gap + referenceBlock.height <= area.height;
    }

    final largest = sizesFor(
      screenHeight *
          OutputStyle.maxLineHeightFactor *
          OutputStyle.scaleOf(theme.scale) /
          OutputStyle.lineHeight,
    );
    if (fits(largest)) return largest;

    var fitting = 0.0;
    var overflowing = largest.text;
    while (overflowing - fitting > _precision) {
      final candidate = (fitting + overflowing) / 2;
      if (fits(sizesFor(candidate))) {
        fitting = candidate;
      } else {
        overflowing = candidate;
      }
    }
    return sizesFor(fitting);
  }

  static const _precision = 0.1;

  final double text;
  final double reference;

  static Size _measure(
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
