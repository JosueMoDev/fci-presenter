enum ImageShade {
  quarter(25),
  half(50),
  threeQuarters(75),
  full(100);

  new(this.percent);

  final int percent;

  double get factor => percent / 100;

  static ImageShade? tryFromPercent(Object? percent) =>
      values.where((shade) => shade.percent == percent).firstOrNull;
}
