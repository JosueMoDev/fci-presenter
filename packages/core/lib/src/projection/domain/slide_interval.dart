enum SlideInterval {
  three(3),
  five(5),
  ten(10);

  new(this.seconds);

  final int seconds;

  Duration get duration => Duration(seconds: seconds);

  static SlideInterval? tryFromSeconds(Object? seconds) =>
      values.where((interval) => interval.seconds == seconds).firstOrNull;
}
