String videoTimeText(Duration time) {
  final hours = time.inHours;
  final minutes = time.inMinutes.remainder(Duration.minutesPerHour);
  final seconds = _twoDigits(time.inSeconds.remainder(60));
  return hours > 0
      ? '$hours:${_twoDigits(minutes)}:$seconds'
      : '$minutes:$seconds';
}

String _twoDigits(int number) => '$number'.padLeft(2, '0');
