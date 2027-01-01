import 'package:core/core.dart';
import 'package:flutter/painting.dart';

TextSpan styledSpan(
  StyledText text,
  TextStyle style, {
  required Color highlight,
}) => TextSpan(
  style: style,
  children: [
    for (final (:text, :formats) in text.runs)
      TextSpan(
        text: text,
        style: TextStyle(
          color: formats.contains(TextFormat.highlight) ? highlight : null,
          fontWeight: formats.contains(TextFormat.bold)
              ? FontWeight.w700
              : null,
          fontStyle: formats.contains(TextFormat.italic)
              ? FontStyle.italic
              : null,
        ),
      ),
  ],
);
