import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/text_shade.dart';

class OutputClock extends StatelessWidget {
  const new({
    required this.fragment,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.isShaded = false,
    super.key,
  });

  static const double _measuredSize = 100;
  static const double _heightFactor = 0.42;
  static const double _maxHeightFactor = 0.8;
  static const _digits = '0123456789';

  final Fragment fragment;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final bool isShaded;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (_, constraints) => _buildFor(constraints.biggest),
    ),
  );

  Widget _buildFor(Size screen) {
    final digitWidth = _digits.split('').map(_widthOf).reduce(max);
    double widthOf(String symbol) =>
        _digits.contains(symbol) ? digitWidth : _widthOf(symbol);

    final symbols = fragment.text.split('');
    final width = symbols.map(widthOf).reduce((sum, next) => sum + next);
    final widest = screen.width * (1 - 2 * OutputStyle.marginFactor) / width;
    final tallest = screen.height / OutputStyle.lineHeight / _measuredSize;
    final scale = [
      min(widest, tallest * _heightFactor * OutputStyle.scaleOf(theme.scale)) *
          textSize.factor,
      widest,
      tallest * _maxHeightFactor,
    ].reduce(min);

    final size = _measuredSize * scale;
    Widget row(TextStyle style) =>
        _row(symbols, (symbol) => widthOf(symbol) * scale, style);

    return Center(
      child: TextShade(
        isShown: isShaded,
        screenHeight: screen.height,
        child: Semantics(
          label: fragment.text,
          excludeSemantics: true,
          child: fragment.layout == FragmentLayout.clockEnding
              ? Stack(
                  textDirection: TextDirection.ltr,
                  children: [
                    row(OutputStyle.endingHalo(size, theme)),
                    row(OutputStyle.ending(size, theme)),
                  ],
                )
              : row(OutputStyle.text(size, theme)),
        ),
      ),
    );
  }

  Widget _row(
    List<String> symbols,
    double Function(String symbol) widthOf,
    TextStyle style,
  ) => Row(
    textDirection: TextDirection.ltr,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final symbol in symbols)
        SizedBox(
          width: widthOf(symbol),
          child: RichText(
            text: TextSpan(text: symbol, style: style),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            softWrap: false,
            overflow: TextOverflow.visible,
          ),
        ),
    ],
  );

  double _widthOf(String symbol) {
    final painter = TextPainter(
      text: TextSpan(
        text: symbol,
        style: OutputStyle.text(_measuredSize, theme),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
