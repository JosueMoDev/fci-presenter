import 'package:core/core.dart';
import 'package:flutter/painting.dart';

enum CardLine { between, left, right, aroundName }

class CardStyle {
  const new _({
    required this.line,
    required this.shade,
    required this.edge,
    this.alignment = Alignment.bottomCenter,
    this.margin = _margin,
    this.topic = 0.1,
    this.preacher = 0.04,
    this.preacherWeight = FontWeight.w500,
  });

  factory of(CardDesign design) => switch (design) {
    CardDesign.classic => _classic,
    CardDesign.side => _side,
    CardDesign.corner => _corner,
    CardDesign.right => _right,
    CardDesign.twoLines => _twoLines,
    CardDesign.top => _top,
  };

  static const double _margin = 0.06;
  static const double _marginWithLine = 0.07;
  static const _dark = Color(0xEB08050C);
  static const _half = Color(0x9E08050C);
  static const _sideDark = Color(0xE008050C);
  static const _sideHalf = Color(0x8508050C);
  static const _clear = Color(0x0008050C);

  static const _fromBottom = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0, 0.34, 0.75],
    colors: [_dark, _half, _clear],
  );

  static const _classic = CardStyle._(
    line: CardLine.between,
    edge: 0.052,
    topic: 0.08,
    preacher: 0.039,
    shade: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      stops: [0, 0.32, 0.72],
      colors: [_dark, _half, _clear],
    ),
  );

  static const _side = CardStyle._(
    line: CardLine.left,
    edge: 0.06,
    alignment: Alignment.bottomLeft,
    margin: _marginWithLine,
    preacherWeight: FontWeight.w400,
    shade: LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment(0.771, 0.219),
      stops: [0, 0.48, 1],
      colors: [_sideDark, _sideHalf, _clear],
    ),
  );

  static const _corner = CardStyle._(
    line: CardLine.between,
    edge: 0.056,
    alignment: Alignment.bottomLeft,
    shade: _fromBottom,
  );

  static const _right = CardStyle._(
    line: CardLine.right,
    edge: 0.06,
    alignment: Alignment.bottomRight,
    margin: _marginWithLine,
    shade: LinearGradient(
      begin: Alignment.bottomRight,
      end: Alignment(-0.754, 0.226),
      stops: [0, 0.54, 1],
      colors: [_sideDark, Color(0x7D08050C), _clear],
    ),
  );

  static const _twoLines = CardStyle._(
    line: CardLine.aroundName,
    edge: 0.056,
    shade: _fromBottom,
  );

  static const _top = CardStyle._(
    line: CardLine.between,
    edge: 0.051,
    alignment: Alignment.topCenter,
    shade: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, 0.34, 0.75],
      colors: [_dark, _half, _clear],
    ),
  );

  final CardLine line;
  final LinearGradient shade;
  final Alignment alignment;
  final double edge;
  final double margin;
  final double topic;
  final double preacher;
  final FontWeight preacherWeight;

  TextAlign get textAlign => switch (alignment.x) {
    < 0 => TextAlign.left,
    > 0 => TextAlign.right,
    _ => TextAlign.center,
  };
}
