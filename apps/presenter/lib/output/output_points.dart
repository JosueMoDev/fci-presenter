import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/output/output_unit.dart';
import 'package:presenter/output/points_layout.dart';

class OutputPoints extends StatelessWidget {
  const new({
    required this.slide,
    this.textSize = OutputTextSize.normal,
    super.key,
  });

  static const double _marginFactor = 0.06;
  static const double _topFactor = 0.038;
  static const double _bottomFactor = 0.04;
  static const double _topicGapFactor = 0.02;
  static const double _topicFactor = 0.029;
  static const _topicColor = Color(0xFFFFCF96);

  final PointsSlide slide;
  final OutputTextSize textSize;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (_, constraints) {
        final unit = outputUnitOf(constraints.biggest);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            unit * _marginFactor,
            unit * _topFactor,
            unit * _marginFactor,
            unit * _bottomFactor,
          ),
          child: Column(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: unit * _topicGapFactor,
            children: [
              if (slide.topic.isNotEmpty) _topic(unit),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, constraints) => _list(constraints.biggest, unit),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _topic(double unit) => RichText(
    text: TextSpan(
      text: slide.topic,
      style: TextStyle(
        inherit: false,
        color: _topicColor,
        fontFamily: AppTheme.family,
        fontSize: unit * _topicFactor,
        fontWeight: FontWeight.w500,
        height: 1.2,
        textBaseline: TextBaseline.alphabetic,
      ),
    ),
    textDirection: TextDirection.ltr,
  );

  Widget _list(Size area, double unit) {
    final layout = PointsLayout.largestThatFit(
      slide,
      area,
      unit: unit,
      textSize: textSize,
    );
    final numberWidth = layout.numberWidth;
    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        spacing: layout.gap,
        children: [
          for (final point in slide.points) ...[
            _row(layout, numberWidth, layout.textOf(point), point),
            for (final subpoint in layout.subpointsOf(point))
              _row(layout, numberWidth, subpoint),
          ],
        ],
      ),
    );
  }

  Widget _row(
    PointsLayout layout,
    double numberWidth,
    TextSpan text, [
    SlidePoint? point,
  ]) => Row(
    textDirection: TextDirection.ltr,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: layout.gap,
    children: [
      SizedBox(
        width: numberWidth,
        child: point == null ? null : _text(layout.numberOf(point)),
      ),
      Expanded(child: _text(text)),
    ],
  );

  Widget _text(TextSpan text) =>
      RichText(text: text, textDirection: TextDirection.ltr);
}
