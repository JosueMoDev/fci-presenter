import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/clock/alarm.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

typedef ClockReading = ({ServiceClock clock, int seconds, bool isFinished});

final Provider<DateTime Function()> clockTimeProvider = Provider(
  (_) => DateTime.now,
);

final NotifierProvider<ServiceClockNotifier, ClockReading>
serviceClockProvider = NotifierProvider(ServiceClockNotifier.new);

class ServiceClockNotifier extends Notifier<ClockReading> {
  Timer? _tick;

  @override
  ClockReading build() {
    ref.onDispose(() => _tick?.cancel());
    return _readingOf(const ServiceClock());
  }

  DateTime get _now => ref.read(clockTimeProvider)();

  ProjectableContent content() {
    final clock = state.clock;
    return ServiceClock.contentOf(
      clock.kind,
      clock.isStarted
          ? clock.secondsAt(_now)
          : idleSecondsOf(clock.kind, ref.read(settingsProvider).timerSeconds),
    );
  }

  void choose(ClockKind kind) {
    if (state.clock.isStarted) return;
    state = _readingOf(ServiceClock(kind: kind));
  }

  void start() {
    if (state.clock.isStarted) return;
    _show(
      state.clock.start(_now, seconds: ref.read(settingsProvider).timerSeconds),
    );
  }

  void toggle() {
    final clock = state.clock;
    if (!clock.isStarted || state.isFinished) return;
    _show(clock.isRunning ? clock.pause(_now) : clock.resume(_now));
  }

  void stop() {
    _tick?.cancel();
    _silence();
    state = _readingOf(state.clock.stop());
    if (_isClock(ref.read(projectionProvider))) {
      ref.read(projectionProvider.notifier).clear();
    }
    final aparts = ref.read(apartOutputsProvider.notifier);
    for (final MapEntry(key: id, value: apart)
        in ref.read(apartOutputsProvider).entries) {
      if (_isClock(apart.projection)) aparts.clear(id);
    }
  }

  void toggleAlarm() {
    if (ref.read(settingsProvider).isAlarmOn) _silence();
    unawaited(ref.read(settingsProvider.notifier).toggleAlarm());
  }

  void _ring() {
    if (!ref.read(settingsProvider).isAlarmOn) return;
    ref.read(alarmProvider)?.ring().ignore();
  }

  void _silence() => ref.read(alarmProvider)?.silence().ignore();

  void _show(ServiceClock clock) {
    _tick?.cancel();
    final now = _now;
    final wasFinished = state.isFinished;
    state = _readingOf(clock);
    if (clock.isRunning && !state.isFinished) {
      _tick = Timer(clock.untilNextSecond(now), () => _show(clock));
    }
    final content = ServiceClock.contentOf(clock.kind, state.seconds);
    if (_isClock(ref.read(projectionProvider))) {
      ref
          .read(projectionProvider.notifier)
          .replace(content, content.fragments.first.id);
    }
    ref.read(apartOutputsProvider.notifier).replace(content);
    if (state.isFinished && !wasFinished) _ring();
  }

  ClockReading _readingOf(ServiceClock clock) {
    final now = _now;
    return (
      clock: clock,
      seconds: clock.secondsAt(now),
      isFinished: clock.isFinishedAt(now),
    );
  }

  bool _isClock(ProjectionState projection) =>
      projection.liveContent?.origin == ServiceClock.origin;
}

int idleSecondsOf(ClockKind kind, int timerSeconds) => switch (kind) {
  ClockKind.timer => timerSeconds,
  ClockKind.stopwatch => 0,
};
