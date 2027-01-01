import 'package:core/core.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/output/card_style.dart';
import 'package:presenter/output/largest_that.dart';
import 'package:presenter/output/output_card.dart';

class OutputCardSizes {
  const new({required this.topic, required this.preacher});

  factory largestThatFit({
    required String topic,
    required String preacher,
    required CardStyle style,
    required Size area,
    required double preacherWidth,
    required double separation,
    required double unit,
    required OutputTextSize textSize,
  }) {
    final name = largestThat(
      (size) => _fits(
        preacher,
        OutputCard.preacherStyle(size, style.preacherWeight),
        Size(preacherWidth, area.height * _maxPreacherShare),
      ),
      wanted: unit * style.preacher * textSize.factor,
    );
    final left =
        area.height -
        separation -
        _heightOf(
          preacher,
          OutputCard.preacherStyle(name, style.preacherWeight),
          preacherWidth,
        );
    return OutputCardSizes(
      preacher: name,
      topic: largestThat(
        (size) =>
            _fits(topic, OutputCard.topicStyle(size), Size(area.width, left)),
        wanted: unit * style.topic * _shareFor(topic.length) * textSize.factor,
      ),
    );
  }

  static const double _maxPreacherShare = 0.35;

  final double topic;
  final double preacher;

  static double _shareFor(int length) => switch (length) {
    <= 16 => 1,
    <= 26 => 0.84,
    <= 42 => 0.68,
    <= 64 => 0.55,
    _ => 0.45,
  };

  static double _heightOf(String text, TextStyle style, double width) {
    if (text.isEmpty) return 0;
    final painter = _painterFor(text, style)..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  static bool _fits(String text, TextStyle style, Size area) {
    if (text.isEmpty) return true;
    final painter = _painterFor(text, style)..layout();
    final longestWord = painter.minIntrinsicWidth;
    painter.dispose();
    return longestWord <= area.width &&
        _heightOf(text, style, area.width) <= area.height;
  }

  static TextPainter _painterFor(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  );
}
