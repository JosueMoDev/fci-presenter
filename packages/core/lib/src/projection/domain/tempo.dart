import 'package:freezed_annotation/freezed_annotation.dart';

part 'tempo.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class Tempo with _$Tempo {
  const factory({
    required DateTime startedAt,
    @Default(Tempo.calmBeatsPerMinute) double beatsPerMinute,
    @Default(0) double firstBeat,
  }) = _Tempo;

  const new _();

  static const double calmBeatsPerMinute = 60;

  static Tempo? tryFromJson(Object? json) => switch (json) {
    {
      'startedAt': final int startedAt,
      'beatsPerMinute': final num beatsPerMinute,
      'firstBeat': final num firstBeat,
    } =>
      Tempo(
        startedAt: DateTime.fromMillisecondsSinceEpoch(startedAt),
        beatsPerMinute: beatsPerMinute.toDouble(),
        firstBeat: firstBeat.toDouble(),
      ),
    _ => null,
  };

  bool get isCalm => beatsPerMinute == calmBeatsPerMinute;

  double beatAt(DateTime now) => firstBeat + beatsIn(now.difference(startedAt));

  double beatsIn(Duration elapsed) =>
      elapsed.inMicroseconds / Duration.microsecondsPerMinute * beatsPerMinute;

  Tempo following(double beatsPerMinute, DateTime beat) => Tempo(
    startedAt: beat,
    beatsPerMinute: beatsPerMinute,
    firstBeat: beatAt(beat).roundToDouble(),
  );

  Tempo calmed(DateTime now) => Tempo(startedAt: now, firstBeat: beatAt(now));

  Map<String, Object?> toJson() => {
    'startedAt': startedAt.millisecondsSinceEpoch,
    'beatsPerMinute': beatsPerMinute,
    'firstBeat': firstBeat,
  };
}
