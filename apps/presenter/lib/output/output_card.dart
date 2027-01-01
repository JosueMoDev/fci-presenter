import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/output_card_sizes.dart';

class OutputCard extends StatelessWidget {
  const new({
    required this.fragment,
    this.textSize = OutputTextSize.normal,
    this.isAnimated = true,
    super.key,
  });

  static const double _marginFactor = 0.05;
  static const double _bottomFactor = 0.09;
  static const double _gapFactor = 0.035;
  static const double _lineWidthFactor = 0.25;
  static const double _lineHeightFactor = 0.0085;
  static const double _riseFactor = 0.04;
  static const _riseDuration = Duration(milliseconds: 600);
  static const _shade = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0, 0.3, 0.62],
    colors: [Color(0xEB06040C), Color(0xA806040C), Color(0x0006040C)],
  );

  static TextStyle topicStyle(double fontSize) => TextStyle(
    inherit: false,
    color: const Color(0xFFFFFFFF),
    fontFamily: AppTheme.family,
    fontSize: fontSize,
    fontWeight: FontWeight.w700,
    letterSpacing: fontSize * -0.02,
    height: 1.12,
    textBaseline: TextBaseline.alphabetic,
  );

  static TextStyle preacherStyle(double fontSize) => TextStyle(
    inherit: false,
    color: const Color(0xFFFFE2BD),
    fontFamily: AppTheme.family,
    fontSize: fontSize,
    fontWeight: FontWeight.w500,
    height: 1.2,
    textBaseline: TextBaseline.alphabetic,
  );

  final Fragment fragment;
  final OutputTextSize textSize;
  final bool isAnimated;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: DecoratedBox(
      decoration: const BoxDecoration(gradient: _shade),
      child: LayoutBuilder(
        builder: (context, constraints) => _rising(constraints.biggest),
      ),
    ),
  );

  Widget _rising(Size screen) => TweenAnimationBuilder<double>(
    tween: Tween(begin: isAnimated ? 0 : 1, end: 1),
    duration: _riseDuration,
    curve: Curves.easeOutCubic,
    builder: (_, progress, child) => Transform.translate(
      offset: Offset(0, screen.height * _riseFactor * (1 - progress)),
      child: Opacity(opacity: progress, child: child),
    ),
    child: _texts(screen),
  );

  Widget _texts(Size screen) {
    final topic = fragment.text;
    final preacher = fragment.attribution ?? '';
    final margin = screen.width * _marginFactor;
    final gap = min(screen.height, screen.width) * _gapFactor;
    final lineHeight = screen.height * _lineHeightFactor;
    final hasBoth = topic.isNotEmpty && preacher.isNotEmpty;
    final sizes = OutputCardSizes.largestThatFit(
      topic: topic,
      preacher: preacher,
      width: screen.width - margin * 2,
      screenHeight: screen.height,
      separation: hasBoth ? gap * 2 + lineHeight : 0,
      textSize: textSize,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        margin,
        0,
        margin,
        screen.height * _bottomFactor,
      ),
      child: Column(
        textDirection: TextDirection.ltr,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (topic.isNotEmpty) _line(topic, topicStyle(sizes.topic)),
          if (hasBoth)
            Container(
              width: screen.height * _lineWidthFactor,
              height: lineHeight,
              margin: EdgeInsets.symmetric(vertical: gap),
              decoration: BoxDecoration(
                color: OutputStyle.warmLine,
                borderRadius: BorderRadius.circular(lineHeight / 2),
              ),
            ),
          if (preacher.isNotEmpty)
            _line(preacher, preacherStyle(sizes.preacher)),
        ],
      ),
    );
  }

  Widget _line(String text, TextStyle style) => RichText(
    text: TextSpan(text: text, style: style),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  );
}
