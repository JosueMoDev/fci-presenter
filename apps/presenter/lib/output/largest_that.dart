double largestThat(
  bool Function(double size) fits, {
  required double wanted,
  double precision = 0.25,
}) {
  if (fits(wanted)) return wanted;
  var fitting = 0.0;
  var overflowing = wanted;
  while (overflowing - fitting > precision) {
    final candidate = (fitting + overflowing) / 2;
    if (fits(candidate)) {
      fitting = candidate;
    } else {
      overflowing = candidate;
    }
  }
  return fitting;
}
