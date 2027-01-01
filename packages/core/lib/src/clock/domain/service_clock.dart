import 'package:core/src/clock/domain/clock_kind.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_clock.freezed.dart';

@freezed
abstract class ServiceClock with _$ServiceClock {
  const factory({
    @Default(ClockKind.timer) ClockKind kind,
    @Default(0) int length,
    @Default(false) bool isStarted,
    @Default(Duration.zero) Duration counted,
    DateTime? runningSince,
  }) = _ServiceClock;

  const new _();

  static const minMinutes = 1;
  static const maxMinutes = 60;
  static const defaultMinutes = 5;
  static const minSeconds = 1;
  static const int maxSeconds = Duration.secondsPerDay - 1;
  static const endingSeconds = 10;
  static const origin = ContentOrigin(module: 'clock', id: 'clock');

  bool get isRunning => runningSince != null;

  Duration elapsedAt(DateTime now) {
    final since = runningSince;
    if (since == null) return counted;
    final running = now.difference(since);
    return running.isNegative ? counted : counted + running;
  }

  bool isFinishedAt(DateTime now) =>
      isStarted &&
      kind == ClockKind.timer &&
      elapsedAt(now) >= Duration(seconds: length);

  int secondsAt(DateTime now) {
    final elapsed = elapsedAt(now).inSeconds;
    return switch (kind) {
      ClockKind.stopwatch => elapsed,
      ClockKind.timer => (length - elapsed).clamp(0, maxSeconds),
    };
  }

  Duration untilNextSecond(DateTime now) => Duration(
    microseconds:
        Duration.microsecondsPerSecond -
        elapsedAt(now).inMicroseconds % Duration.microsecondsPerSecond,
  );

  ServiceClock start(DateTime now, {int minutes = 0, int seconds = 0}) =>
      ServiceClock(
        kind: kind,
        length: (minutes * Duration.secondsPerMinute + seconds).clamp(
          minSeconds,
          maxSeconds,
        ),
        isStarted: true,
        runningSince: now,
      );

  ServiceClock pause(DateTime now) =>
      copyWith(counted: elapsedAt(now), runningSince: null);

  ServiceClock resume(DateTime now) =>
      isStarted && !isRunning ? copyWith(runningSince: now) : this;

  ServiceClock stop() => ServiceClock(kind: kind);

  static ProjectableContent contentOf(ClockKind kind, int seconds) =>
      ProjectableContent(
        origin: origin,
        title: switch (kind) {
          ClockKind.timer => 'Temporizador',
          ClockKind.stopwatch => 'Cronómetro',
        },
        fragments: [
          Fragment(
            id: 'time',
            text: textOf(seconds),
            layout: isEnding(kind, seconds)
                ? FragmentLayout.clockEnding
                : FragmentLayout.clock,
          ),
        ],
      );

  static bool isEnding(ClockKind kind, int seconds) =>
      kind == ClockKind.timer && seconds <= endingSeconds;

  static String textOf(int seconds) {
    String two(int number) => '$number'.padLeft(2, '0');
    final hours = seconds ~/ Duration.secondsPerHour;
    final minutes = seconds ~/ Duration.secondsPerMinute % 60;
    final rest = two(seconds % Duration.secondsPerMinute);
    return hours > 0 ? '$hours:${two(minutes)}:$rest' : '${two(minutes)}:$rest';
  }
}
