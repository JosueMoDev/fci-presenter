import 'package:core/core.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/output/output_card.dart';

class OutputCardSizes {
  const new({required this.topic, required this.preacher});

  factory largestThatFit({
    required String topic,
    required String preacher,
    required double width,
    required double screenHeight,
    required double separation,
    required OutputTextSize textSize,
  }) {
    OutputCardSizes sizesFor(double scale) => OutputCardSizes(
      topic: screenHeight * _topicFactor * scale,
      preacher: screenHeight * _preacherFactor * scale,
    );

    bool fits(double scale) {
      final sizes = sizesFor(scale);
      final topicBlock = _measure(
        topic,
        OutputCard.topicStyle(sizes.topic),
        width,
      );
      final preacherBlock = _measure(
        preacher,
        OutputCard.preacherStyle(sizes.preacher),
        width,
      );
      return topicBlock.width <= width &&
          preacherBlock.width <= width &&
          topicBlock.height + separation + preacherBlock.height <=
              screenHeight * _maxHeightFactor;
    }

    final normal = _largestScale(fits, 1);
    final wanted = normal * textSize.factor;
    return sizesFor(
      textSize.factor <= 1 ? wanted : _largestScale(fits, wanted),
    );
  }

  static const _topicFactor = 0.144;
  static const _preacherFactor = 0.0665;
  static const _maxHeightFactor = 0.62;
  static const _precision = 0.002;

  final double topic;
  final double preacher;

  static double _largestScale(bool Function(double scale) fits, double wanted) {
    if (fits(wanted)) return wanted;
    var fitting = 0.0;
    var overflowing = wanted;
    while (overflowing - fitting > _precision) {
      final candidate = (fitting + overflowing) / 2;
      if (fits(candidate)) {
        fitting = candidate;
      } else {
        overflowing = candidate;
      }
    }
    return fitting;
  }

  static Size _measure(String text, TextStyle style, double maxWidth) {
    if (text.isEmpty) return Size.zero;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    final longestWordWidth = painter.minIntrinsicWidth;
    painter.layout(maxWidth: maxWidth);
    final size = Size(longestWordWidth, painter.height);
    painter.dispose();
    return size;
  }
}
