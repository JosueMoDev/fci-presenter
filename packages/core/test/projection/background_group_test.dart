import 'dart:math';

import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  List<String> drawMany(
    List<String> images,
    int times, {
    required int seed,
    String? shown,
  }) {
    final random = Random(seed);
    final drawn = <String>[];
    var pending = <String>[];
    var last = shown;
    for (var turn = 0; turn < times; turn++) {
      final draw = drawImage(
        images: images,
        pending: pending,
        shown: last,
        random: random,
      );
      pending = draw.pending;
      last = draw.image;
      if (last != null) drawn.add(last);
    }
    return drawn;
  }

  test('043 CA-05 all of them come out before any repeats', () {
    const images = ['a', 'b', 'c', 'd'];
    for (var seed = 0; seed < 200; seed++) {
      final drawn = drawMany(images, 12, seed: seed);
      expect(drawn.sublist(0, 4).toSet(), images.toSet());
      for (var index = 1; index < drawn.length; index++) {
        expect(drawn[index], isNot(drawn[index - 1]));
      }
      for (final name in images) {
        expect(drawn.where((it) => it == name).length, inInclusiveRange(2, 4));
      }
    }
  });

  test('043 CA-05 the one on screen waits for its turn', () {
    for (var seed = 0; seed < 50; seed++) {
      final drawn = drawMany(['a', 'b', 'c'], 3, seed: seed, shown: 'a');
      expect(drawn.first, isNot('a'));
      expect(drawn.toSet(), {'a', 'b', 'c'});
    }
  });

  test('043 CA-09 with nothing else to show there is no image', () {
    final draw = drawImage(
      images: ['a'],
      pending: [],
      shown: 'a',
      random: Random(1),
    );
    expect(draw.image, isNull);
  });

  test('043 CA-04 the times are 30 s, 1, 5 and 10 minutes, or each song', () {
    expect(
      [
        for (final pace in BackgroundPace.values)
          if (pace != BackgroundPace.eachLine) pace.duration?.inSeconds,
      ],
      [30, 60, 300, 600, null],
    );
  });

  test('043 CA-10 the group travels with the session', () {
    for (final pace in BackgroundPace.values) {
      final session = Session(
        projection: const ProjectionState(),
        background: 'image:a.jpg',
        backgroundGroup: BackgroundGroup(
          images: ['a.jpg', 'b.jpg'],
          pace: pace,
        ),
      );
      expect(Session.fromJson(session.toJson()), session);
    }
  });

  test('043 CA-10 an older or damaged session still opens', () {
    const old = Session(
      projection: ProjectionState(),
      background: 'image:a.jpg',
    );
    final json = old.toJson();
    expect(json.containsKey('backgroundGroup'), isFalse);
    expect(Session.fromJson(json), old);
    for (final damaged in [
      'x',
      {'images': 3, 'pace': 'oneMinute'},
      {
        'images': ['a.jpg'],
        'pace': 'oneMinute',
      },
    ]) {
      expect(Session.fromJson({...json, 'backgroundGroup': damaged}), old);
    }
  });

  test('043 CA-08 only a file or a video on screen covers the background', () {
    final file = ServiceFile.pdf(
      id: 'p',
      name: 'a.pdf',
      file: 'servicio-p.pdf',
      pageCount: 1,
    );
    final state = ProjectionState(
      liveContent: file,
      liveFragment: file.fragments.first,
    );
    expect(state.coversBackground, isTrue);
    expect(
      state.copyWith(mode: ProjectionMode.textHidden).coversBackground,
      isFalse,
    );
    expect(const ProjectionState().coversBackground, isFalse);
  });
}
