import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  final start = DateTime(2027, 1, 1, 10);

  TapTempo tapped(List<int> gaps) {
    var now = start;
    var taps = const TapTempo().tap(now);
    for (final gap in gaps) {
      now = now.add(Duration(milliseconds: gap));
      taps = taps.tap(now);
    }
    return taps;
  }

  test('045 CA-03 four taps give the speed', () {
    expect(tapped([500, 500]).beatsPerMinute, isNull);
    expect(tapped([500, 500, 500]).beatsPerMinute, closeTo(120, 0.01));
    expect(tapped([480, 520, 510, 490]).beatsPerMinute, closeTo(120, 0.01));
  });

  test('045 CA-03 the last taps correct it', () {
    final taps = tapped([...List.filled(6, 500), ...List.filled(7, 1000)]);
    expect(taps.beatsPerMinute, closeTo(60, 0.01));
  });

  test('045 CA-04 taps far apart start over, and a bounce is ignored', () {
    expect(tapped([500, 500, 2100]).count, 1);
    expect(tapped([500, 500, -500]).count, 1);
    expect(tapped([500, 50, 450]).count, 3);
  });

  test('045 CA-06 no speed goes beyond three beats a second', () {
    for (final gap in [200, 250, 300, 333, 400, 700, 1500, 2000]) {
      expect(
        tapped([gap, gap, gap]).beatsPerMinute,
        inInclusiveRange(TapTempo.slowest, TapTempo.fastest),
      );
    }
    expect(TapTempo.fastest / 60, lessThanOrEqualTo(3));
  });

  test('045 CA-03 a new speed lands on the tap and calming keeps the beat', () {
    final calm = Tempo(startedAt: start);
    final tap = start.add(const Duration(milliseconds: 4300));
    final fast = calm.following(120, tap);
    expect(fast.beatAt(tap), 4);
    expect(fast.beatAt(tap.add(const Duration(seconds: 1))), 6);
    final again = fast.calmed(tap.add(const Duration(milliseconds: 250)));
    expect(again.isCalm, isTrue);
    expect(again.beatAt(tap.add(const Duration(milliseconds: 250))), 4.5);
  });

  test('050 CA-09 what a song keeps survives, and damage means none', () {
    final motion = SongBackground.motion(
      MotionBackground(
        motion: BackgroundMotion.wave,
        tempo: Tempo(startedAt: start, beatsPerMinute: 97.5, firstBeat: 3),
      ),
    );
    const images = SongBackground.images(
      BackgroundGroup(
        images: ['a.jpg', 'b.jpg'],
        pace: BackgroundPace.eachLine,
      ),
    );
    for (final background in [motion, images]) {
      expect(SongBackground.tryFromJson(background.toJson()), background);
    }
    expect(motion.imageNames, isEmpty);
    expect(motion.renamed({'a.jpg': 'z.jpg'}), motion);
    expect(images.renamed({'a.jpg': 'z.jpg'}).imageNames, ['z.jpg', 'b.jpg']);
    for (final damaged in [
      null,
      'x',
      <String, Object?>{},
      {'motion': 'x'},
      {
        'images': {'images': <String>[], 'pace': 'oneMinute'},
      },
    ]) {
      expect(SongBackground.tryFromJson(damaged), isNull);
    }
  });
}
