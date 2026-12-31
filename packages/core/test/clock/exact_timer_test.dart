import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime.utc(2027, 1, 3, 9);

  test('039 CA-01 dura exactamente lo elegido', () {
    for (final seconds in [1, 330, 86399]) {
      final clock = const ServiceClock().start(start, seconds: seconds);
      expect(clock.secondsAt(start), seconds);
      final last = start.add(Duration(seconds: seconds - 1));
      final end = start.add(Duration(seconds: seconds));
      expect(clock.isFinishedAt(last), isFalse);
      expect(clock.isFinishedAt(end), isTrue);
    }
    expect(ServiceClock.textOf(86399), '23:59:59');
  });

  test('039 CA-05 se guardan el tiempo exacto y la campana', () {
    const settings = AppSettings(exactTimer: 5430, isAlarmOn: false);
    expect(AppSettings.fromJson(settings.toJson()), settings);
    expect(settings.timerSeconds, 5430);
  });

  test('039 CA-05 lo guardado antes se conserva', () {
    final settings = AppSettings.fromJson({'timerMinutes': 12});
    expect(settings.timerSeconds, 720);
    expect(settings.isAlarmOn, isTrue);
  });

  test('039 un tiempo guardado que no es válido se ignora', () {
    for (final wrong in [0, 86400, 'x']) {
      expect(AppSettings.fromJson({'exactTimer': wrong}).timerSeconds, 300);
    }
  });
}
