enum OutputTextSize {
  seventy(70),
  eighty(80),
  ninety(90),
  normal(100),
  oneHundredTen(110),
  oneHundredTwenty(120),
  oneHundredThirty(130);

  new(this.percent);

  final int percent;

  double get factor => percent / 100;

  static OutputTextSize? tryFromPercent(Object? percent) =>
      values.where((size) => size.percent == percent).firstOrNull;
}
