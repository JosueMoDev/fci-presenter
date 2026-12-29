import 'package:flutter/painting.dart';

abstract final class OutputStyle {
  static const double marginFactor = 0.05;
  static const double maxLineHeightFactor = 0.15;
  static const double maxReferenceLineHeightFactor = 0.05;
  static const double referenceToTextRatio = 0.6;
  static const double lineHeight = 1.2;

  static const black = Color(0xFF000000);

  static TextStyle text(double fontSize) => TextStyle(
    inherit: false,
    color: const Color(0xFFFFFFFF),
    fontSize: fontSize,
    fontWeight: FontWeight.w600,
    height: lineHeight,
    textBaseline: TextBaseline.alphabetic,
  );
}
