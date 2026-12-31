import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2027, 1, 3, 9);
  DateTime after(int milliseconds) =>
      start.add(Duration(milliseconds: milliseconds));
  final timer = const ServiceClock().start(start, minutes: 5);
  final stopwatch = const ServiceClock(kind: ClockKind.stopwatch)
      .start(start, minutes: 5);

  test('038 CA-01 el temporizador baja y el cronómetro sube', () {
    expect(timer.secondsAt(start), 300);
    expect(timer.secondsAt(after(999)), 300);
    expect(timer.secondsAt(after(1000)), 299);
    expect(timer.secondsAt(after(299999)), 1);
    expect(stopwatch.secondsAt(after(999)), 0);
    expect(stopwatch.secondsAt(after(1000)), 1);
    expect(stopwatch.secondsAt(after(3600000)), 3600);
  });

  test('038 CA-01 sabe cuánto falta para el próximo segundo', () {
    expect(timer.untilNextSecond(start), const Duration(seconds: 1));
    expect(
      timer.untilNextSecond(after(1700)),
      const Duration(milliseconds: 300),
    );
  });

  test('038 CA-05 pausar y seguir continúan desde el mismo segundo', () {
    final paused = timer.pause(after(10400));
    expect(paused.isRunning, isFalse);
    expect(paused.secondsAt(after(900000)), 290);
    final resumed = paused.resume(after(900000));
    expect(resumed.secondsAt(after(900000)), 290);
    expect(resumed.secondsAt(after(900600)), 289);
  });

  test('038 CA-09 se queda en cero', () {
    expect(timer.isFinishedAt(after(299999)), isFalse);
    expect(timer.isFinishedAt(after(300000)), isTrue);
    expect(timer.secondsAt(after(500000)), 0);
    expect(stopwatch.isFinishedAt(after(9000000)), isFalse);
  });

  test('038 CA-01 un reloj que se atrasa no da números negativos', () {
    expect(timer.secondsAt(after(-60000)), 300);
    expect(stopwatch.secondsAt(after(-60000)), 0);
  });

  test('038 CA-08 terminar conserva el selector', () {
    expect(stopwatch.stop(), const ServiceClock(kind: ClockKind.stopwatch));
  });

  test('038 el texto lleva horas solo desde una hora', () {
    expect(ServiceClock.textOf(0), '00:00');
    expect(ServiceClock.textOf(503), '08:23');
    expect(ServiceClock.textOf(3600), '1:00:00');
  });

  test('038 CA-15 viaja a las salidas', () {
    final content = ServiceClock.contentOf(ClockKind.timer, 503);
    final state = ProjectionState(
      liveContent: content,
      liveFragment: content.fragments.single,
    );
    expect(ProjectionState.fromJson(state.toJson()), state);
  });

  test('038 CA-02 los minutos elegidos se guardan', () {
    expect(const AppSettings().timerMinutes, 5);
    const settings = AppSettings(timerMinutes: 12);
    expect(AppSettings.fromJson(settings.toJson()), settings);
    for (final wrong in [0, 61, 'x', null]) {
      expect(AppSettings.fromJson({'timerMinutes': wrong}).timerMinutes, 5);
    }
  });
}
