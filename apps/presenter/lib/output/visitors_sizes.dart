import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/painting.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_text_sizes.dart';

class VisitorsSizes {
  const new({required this.name, required this.message, required this.screen});

  factory largestThatFit({
    required String message,
    required List<String> names,
    required Size screen,
    required ProjectionTheme theme,
    required OutputTextSize textSize,
  }) {
    VisitorsSizes sizesFor(double size) => VisitorsSizes(
      name: size,
      message: names.isEmpty ? size : _messageBeside(size, screen),
      screen: screen,
    );
    final largest =
        screen.height *
        (names.isEmpty ? _closingLineFactor : _nameLineFactor) *
        OutputStyle.scaleOf(theme.scale) *
        max(1, textSize.factor) /
        OutputStyle.lineHeight;
    var fitting = 0.0;
    var overflowing = largest;
    if (sizesFor(largest)._fits(message, names, theme)) {
      fitting = largest;
    } else {
      while (overflowing - fitting > _precision) {
        final candidate = (fitting + overflowing) / 2;
        if (sizesFor(candidate)._fits(message, names, theme)) {
          fitting = candidate;
        } else {
          overflowing = candidate;
        }
      }
    }
    return sizesFor(fitting * min(1, textSize.factor));
  }

  static const _nameLineFactor = 0.2;
  static const _closingLineFactor = 0.25;
  static const _messageRatio = 0.7;
  static const _minMessageFactor = 0.055;
  static const _rowGapRatio = 0.25;
  static const _separationFactor = 0.07;
  static const _wrappedLines = 1.5;
  static const _precision = 0.5;

  final double name;
  final double message;
  final Size screen;

  EdgeInsets get margin => EdgeInsets.symmetric(
    horizontal: screen.width * OutputStyle.marginFactor,
    vertical: screen.height * OutputStyle.marginFactor,
  );

  Size get area => margin.deflateSize(screen);

  double get rowGap => name * _rowGapRatio;

  double get separation => screen.height * _separationFactor;

  static double _messageBeside(double name, Size screen) => min(
    max(name * _messageRatio, screen.height * _minMessageFactor),
    screen.height * OutputStyle.maxLineHeightFactor / OutputStyle.lineHeight,
  );

  bool _fits(String text, List<String> names, ProjectionTheme theme) {
    final title = OutputTextSizes.measure(text, message, area.width, theme);
    if (title.width > area.width) return false;
    var height = title.height + separation;
    for (final (index, written) in names.indexed) {
      final line = OutputTextSizes.measure(written, name, area.width, theme);
      final isWrapped =
          line.height > name * OutputStyle.lineHeight * _wrappedLines;
      if (isWrapped || line.width > area.width) return false;
      height += line.height + (index == 0 ? 0 : rowGap);
    }
    return height <= area.height;
  }
}
