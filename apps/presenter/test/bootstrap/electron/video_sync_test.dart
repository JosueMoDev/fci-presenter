import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/output/video_beat.dart';
import 'package:presenter/output/video_follower.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_bible.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/fake_videos.dart';

const _file = 'servicio-uno.mp4';

void main() {
  setUpAll(FakeAssets.prepare);

  testWidgets('034 CA-13 the panel tells the outputs where it is', (
    tester,
  ) async {
    final assets = FakeAssets();
    final video = storedVideo(assets, 'uno');
    final container = ProviderContainer(
      overrides: [
        displayGatewayProvider.overrideWithValue(FakeDisplayGateway()),
        ...FakeBible().overrides,
        ...assets.overrides,
      ],
    );
    var changes = 0;
    listenOutputContents(container, () => changes++);
    VideoBeat? beat() => OutputContent.fromJson(
      jsonDecode(jsonEncode(OutputContent.of(container, 'hall').toJson())),
    ).video;
    await tester.pumpAndSettle();
    expect(beat(), isNull);

    container
        .read(projectionProvider.notifier)
        .project(video, video.fragments.single);
    await tester.pump();
    await tester.pump();
    final clip = assets.videos.playing.single
      ..move(position: const Duration(seconds: 9));
    await tester.pump(const Duration(milliseconds: 300));
    expect(beat()?.file, _file);
    expect(beat()?.isPlaying, isTrue);
    expect(beat()?.position, const Duration(seconds: 9));

    clip.move(isPlaying: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(beat()?.isPlaying, isFalse);
    changes = 0;
    await tester.pump(const Duration(seconds: 2));
    expect(changes, 0);

    container.read(projectionProvider.notifier).clear();
    await tester.pump();
    expect(beat(), isNull);
    container.dispose();
    await tester.pump();
  });

  group('034 CA-13 an output', () {
    final now = DateTime(2027);
    late FakeVideos videos;
    late VideoFollower follower;

    setUp(() {
      videos = FakeVideos();
      follower = VideoFollower(
        open: (file) => videos.open(Uri.file('/$file')),
        now: () => now,
      );
    });

    VideoBeat at(int milliseconds, {bool isPlaying = true}) => VideoBeat(
      file: _file,
      position: Duration(milliseconds: milliseconds),
      playingSince: isPlaying ? now : null,
    );

    testWidgets('follows without sound', (tester) async {
      await follower.follow(at(5000));
      final clip = videos.clips.single;
      expect(clip.volume, 0);
      expect(clip.moment.value.isPlaying, isTrue);
      expect(clip.seeks.single, const Duration(seconds: 5));
      expect(follower.clip.value, clip);

      await follower.follow(at(5100));
      expect(clip.speed, greaterThan(1));
      await follower.follow(at(4900));
      expect(clip.speed, lessThan(1));
      await follower.follow(at(5010));
      expect(clip.speed, 1);
      expect(clip.seeks, hasLength(1));

      await follower.follow(at(5200, isPlaying: false));
      expect(clip.moment.value.isPlaying, isFalse);
      expect(clip.moment.value.position, const Duration(milliseconds: 5200));

      await follower.follow(null);
      await tester.pump();
      expect(follower.clip.value, isNull);
      expect(clip.isDisposed, isTrue);
      follower.dispose();
    });

    testWidgets('does not start again when it ends first', (tester) async {
      await follower.follow(at(119900));
      final clip = videos.clips.single..end();
      await follower.follow(at(119950));
      expect(clip.moment.value.isPlaying, isFalse);
      follower.dispose();
      await tester.pump();
      expect(clip.isDisposed, isTrue);
    });

    testWidgets('keeps only the last video it was told', (tester) async {
      final first = follower.follow(at(0));
      await follower.follow(const VideoBeat(file: 'servicio-dos.mp4'));
      await first;
      await tester.pump();
      expect(videos.alive.single.name, 'servicio-dos.mp4');
      follower.dispose();
      await tester.pump();
    });
  });
}
