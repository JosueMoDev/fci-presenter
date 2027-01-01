enum BackgroundPace {
  halfMinute(Duration(seconds: 30)),
  oneMinute(Duration(minutes: 1)),
  fiveMinutes(Duration(minutes: 5)),
  tenMinutes(Duration(minutes: 10)),
  eachSong(null),
  eachLine(null);

  new(this.duration);

  final Duration? duration;
}
