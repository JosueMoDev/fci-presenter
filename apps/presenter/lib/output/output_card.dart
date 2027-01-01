import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/card_style.dart';
import 'package:presenter/output/output_card_sizes.dart';
import 'package:presenter/output/output_unit.dart';

class OutputCard extends StatelessWidget {
  const new({
    required this.fragment,
    this.textSize = OutputTextSize.normal,
    this.isAnimated = true,
    super.key,
  });

  static const double _gapFactor = 0.017;
  static const double _lineGapFactor = 0.028;
  static const double _lineLengthFactor = 0.14;
  static const double _shortLineFactor = 0.1;
  static const double _lineWidthFactor = 0.005;
  static const double _sideLineWidthFactor = 0.007;
  static const double _riseFactor = 0.04;
  static const _riseDuration = Duration(milliseconds: 600);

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

  static TextStyle preacherStyle(double fontSize, FontWeight weight) =>
      TextStyle(
        inherit: false,
        color: const Color(0xFFFFE2BD),
        fontFamily: AppTheme.family,
        fontSize: fontSize,
        fontWeight: weight,
        height: 1.2,
        textBaseline: TextBaseline.alphabetic,
      );

  final Fragment fragment;
  final OutputTextSize textSize;
  final bool isAnimated;

  CardStyle get _style => CardStyle.of(fragment.design);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: _style.shade),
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
    final style = _style;
    final unit = outputUnitOf(screen);
    final topic = fragment.text;
    final preacher = fragment.attribution ?? '';
    final gap = unit * _gapFactor;
    final hasBoth = topic.isNotEmpty && preacher.isNotEmpty;
    final hasLineBetween = hasBoth && style.line == CardLine.between;
    final isBeside =
        style.line == CardLine.left || style.line == CardLine.right;
    final besideWidth = unit * (_sideLineWidthFactor + _lineGapFactor);
    final width =
        screen.width - unit * style.margin * 2 - (isBeside ? besideWidth : 0);
    final aroundWidth = unit * (_shortLineFactor + _lineGapFactor) * 2;
    final sizes = OutputCardSizes.largestThatFit(
      topic: topic,
      preacher: preacher,
      style: style,
      area: Size(width, screen.height - unit * style.edge * 2),
      preacherWidth: style.line == CardLine.aroundName
          ? width - aroundWidth
          : width,
      separation: !hasBoth
          ? 0
          : hasLineBetween
          ? gap * 2 + unit * _lineWidthFactor
          : gap,
      unit: unit,
      textSize: textSize,
    );
    final name = _text(
      preacher,
      preacherStyle(sizes.preacher, style.preacherWeight),
    );
    final texts = Column(
      textDirection: TextDirection.ltr,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: switch (style.textAlign) {
        TextAlign.left => CrossAxisAlignment.start,
        TextAlign.right => CrossAxisAlignment.end,
        _ => CrossAxisAlignment.center,
      },
      spacing: gap,
      children: [
        if (topic.isNotEmpty) _text(topic, topicStyle(sizes.topic)),
        if (hasLineBetween)
          _line(unit * _lineLengthFactor, unit * _lineWidthFactor),
        if (preacher.isNotEmpty)
          if (style.line == CardLine.aroundName)
            _betweenLines(name, unit)
          else
            name,
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: unit * style.margin,
        vertical: unit * style.edge,
      ),
      child: Align(
        alignment: style.alignment,
        child: isBeside ? _besideLine(texts, unit) : texts,
      ),
    );
  }

  Widget _besideLine(Widget texts, double unit) {
    final side = BorderSide(
      color: OutputStyle.warmLine,
      width: unit * _sideLineWidthFactor,
    );
    final isLeft = _style.line == CardLine.left;
    final gap = unit * (_sideLineWidthFactor + _lineGapFactor);
    return CustomPaint(
      painter: _SideLinePainter(side: side, isLeft: isLeft),
      child: Padding(
        padding: EdgeInsets.only(
          left: isLeft ? gap : 0,
          right: isLeft ? 0 : gap,
        ),
        child: texts,
      ),
    );
  }

  Widget _betweenLines(Widget name, double unit) {
    final line = _line(unit * _shortLineFactor, unit * _lineWidthFactor);
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisSize: MainAxisSize.min,
      spacing: unit * _lineGapFactor,
      children: [
        line,
        Flexible(child: name),
        line,
      ],
    );
  }

  Widget _line(double length, double width) => Container(
    width: length,
    height: width,
    decoration: BoxDecoration(
      color: OutputStyle.warmLine,
      borderRadius: BorderRadius.circular(width / 2),
    ),
  );

  Widget _text(String text, TextStyle style) => RichText(
    text: TextSpan(text: text, style: style),
    textAlign: _style.textAlign,
    textDirection: TextDirection.ltr,
  );
}

class _SideLinePainter extends CustomPainter {
  const new({required this.side, required this.isLeft});

  final BorderSide side;
  final bool isLeft;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(
        isLeft ? 0 : size.width - side.width,
        0,
        side.width,
        size.height,
      ),
      Radius.circular(side.width / 2),
    ),
    Paint()..color = side.color,
  );

  @override
  bool shouldRepaint(_SideLinePainter old) =>
      old.side != side || old.isLeft != isLeft;
}
