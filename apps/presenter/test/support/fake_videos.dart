import 'dart:async';

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/features/video/video_preview.dart';
import 'package:presenter/output/video_clip.dart';

import 'fake_assets.dart';

XFile videoFile(String name) => pickedFile(
  name,
  bytes: [0, 0, 0, 20, ...'ftypisom'.codeUnits, ...name.codeUnits],
);

ProjectableContent storedVideo(FakeAssets assets, String id) {
  final file = 'servicio-$id.mp4';
  assets.saved[file] = Uint8List(1);
  return ServiceFile.video(id: id, name: '$id.mp4', file: file);
}

class FakeVideos implements VideoConverter {
  final List<FakeClip> clips = [];
  final Set<String> converted = {};
  bool canOpenAll = true;
  bool canConvertAll = false;
  bool convertsWell = true;
  bool canRepeat = true;
  Completer<void>? gate;

  Iterable<FakeClip> get playing =>
      clips.where((clip) => clip.moment.value.isPlaying && !clip.isDisposed);

  Iterable<FakeClip> get alive => clips.where((clip) => !clip.isDisposed);

  List<Override> get overrides => [
    openVideoProvider.overrideWithValue(open),
    videoConverterProvider.overrideWithValue(this),
    canRepeatVideoProvider.overrideWithValue(canRepeat),
  ];

  Future<VideoClip?> open(Uri address) async {
    final name = address.pathSegments.last;
    if (!canOpenAll && !converted.contains(name)) return null;
    final clip = FakeClip(name);
    clips.add(clip);
    return clip;
  }

  @override
  Future<bool> canConvert(String file) async => canConvertAll;

  @override
  Future<bool> convert(String file, {required String into}) async {
    await gate?.future;
    if (convertsWell) converted.add(into);
    return convertsWell;
  }

  @override
  Future<void> cancel() async {
    convertsWell = false;
    gate?.complete();
  }
}

class FakeClip implements VideoClip {
  new(this.name);

  static const length = Duration(minutes: 2);

  final String name;
  double volume = 1;
  double speed = 1;
  bool isDisposed = false;
  final List<Duration> seeks = [];

  @override
  final ValueNotifier<VideoMoment> moment = ValueNotifier((
    position: Duration.zero,
    duration: length,
    isPlaying: false,
    hasEnded: false,
  ));

  @override
  double get aspectRatio => 9 / 16;

  @override
  Widget buildView() => Text(name, textDirection: TextDirection.ltr);

  void move({Duration? position, bool? isPlaying, bool? hasEnded}) {
    final now = moment.value;
    moment.value = (
      position: position ?? now.position,
      duration: now.duration,
      isPlaying: isPlaying ?? now.isPlaying,
      hasEnded: hasEnded ?? now.hasEnded,
    );
  }

  void end() => move(position: length, isPlaying: false, hasEnded: true);

  @override
  Future<Duration> readPosition() async => moment.value.position;

  @override
  Future<void> play() async => move(isPlaying: true);

  @override
  Future<void> pause() async => move(isPlaying: false);

  @override
  Future<void> seekTo(Duration position) async {
    seeks.add(position);
    move(position: position);
  }

  @override
  Future<void> setVolume(double volume) async => this.volume = volume;

  @override
  Future<void> setSpeed(double speed) async => this.speed = speed;

  @override
  Future<void> dispose() async => isDisposed = true;
}
