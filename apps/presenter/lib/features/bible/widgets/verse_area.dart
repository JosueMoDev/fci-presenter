import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

Rect? verseArea(GlobalKey paragraph, TextRange range) {
  final text = paragraph.currentContext?.findRenderObject();
  if (text is! RenderParagraph) return null;
  final boxes = text.getBoxesForSelection(
    TextSelection(baseOffset: range.start, extentOffset: range.end),
  );
  if (boxes.isEmpty) return null;
  return boxes
      .map((box) => box.toRect())
      .reduce((whole, line) => whole.expandToInclude(line));
}
