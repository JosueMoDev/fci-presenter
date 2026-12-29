import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

class RenderedText {
  new(WidgetTester tester, String text)
    : this._(tester, find.text(text, findRichText: true));

  new _(WidgetTester tester, Finder finder)
    : rect = tester.getRect(finder),
      _paragraph = tester.renderObject<RenderParagraph>(finder);

  final Rect rect;
  final RenderParagraph _paragraph;

  double get _scale => rect.width / _paragraph.size.width;

  double get fontSize => (_paragraph.text.style?.fontSize ?? 0) * _scale;

  bool get isComplete {
    final painter = _painterFor(_paragraph.text.toPlainText(), 1)
      ..layout(maxWidth: rect.width + 0.5);
    final isInsideItsBox = painter.height <= rect.height + 0.5;
    painter.dispose();
    return isInsideItsBox && !_paragraph.didExceedMaxLines;
  }

  bool fits(Size area, {required double maxLineHeight, double growth = 1}) {
    final text = _paragraph.text.toPlainText();
    final wordsFit = text
        .split(RegExp(r'\s+'))
        .every((word) => _measure(word, growth).width <= area.width + 0.5);
    final block = _measure(text, growth, maxWidth: area.width + 0.5);
    return wordsFit &&
        block.height <= area.height + 0.5 &&
        block.lineHeight <= maxLineHeight + 0.5;
  }

  ({double width, double height, double lineHeight}) _measure(
    String text,
    double growth, {
    double maxWidth = double.infinity,
  }) {
    final painter = _painterFor(text, growth)..layout(maxWidth: maxWidth);
    final measure = (
      width: painter.width,
      height: painter.height,
      lineHeight: painter.preferredLineHeight,
    );
    painter.dispose();
    return measure;
  }

  TextPainter _painterFor(String text, double growth) => TextPainter(
    text: TextSpan(
      text: text,
      style: _paragraph.text.style?.copyWith(fontSize: fontSize * growth),
    ),
    textAlign: _paragraph.textAlign,
    textDirection: TextDirection.ltr,
  );
}
