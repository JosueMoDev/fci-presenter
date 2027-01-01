class TapTempo {
  const new([this._taps = const []]);

  static const minTaps = 4;
  static const double slowest = 40;
  static const double fastest = 180;
  static const _maxTaps = 8;
  static const _longestGap = Duration(seconds: 2);
  static const _shortestGap = Duration(milliseconds: 200);

  final List<DateTime> _taps;

  int get count => _taps.length;

  double? get beatsPerMinute {
    if (count < minTaps) return null;
    final span = _taps.last.difference(_taps.first);
    var beats =
        (count - 1) * Duration.microsecondsPerMinute / span.inMicroseconds;
    while (beats > fastest) {
      beats /= 2;
    }
    while (beats < slowest) {
      beats *= 2;
    }
    return beats;
  }

  TapTempo tap(DateTime now) {
    final last = _taps.lastOrNull;
    if (last == null) return TapTempo([now]);
    final gap = now.difference(last);
    if (gap.isNegative || gap > _longestGap) return TapTempo([now]);
    if (gap < _shortestGap) return this;
    final taps = [..._taps, now];
    return TapTempo(
      taps.length > _maxTaps ? taps.sublist(taps.length - _maxTaps) : taps,
    );
  }
}
