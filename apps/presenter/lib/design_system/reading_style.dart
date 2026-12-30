import 'package:flutter/painting.dart';
import 'package:presenter/design_system/app_colors.dart';

abstract final class ReadingStyle {
  static const family = 'Georgia';
  static const fallback = ['Noto Serif', 'Liberation Serif', 'serif'];

  static const text = TextStyle(
    color: AppColors.text,
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 20,
    height: 1.8,
  );
  static const title = TextStyle(
    color: AppColors.text,
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 36,
  );
  static const heading = TextStyle(
    color: AppColors.text,
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );
  static const verseNumber = TextStyle(
    color: AppColors.mutedText,
    fontSize: 16,
  );
}
