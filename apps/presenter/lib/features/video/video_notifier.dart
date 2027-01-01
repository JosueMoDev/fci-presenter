import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/output/video_clip.dart';

final Provider<OpenVideo> openVideoProvider = Provider(
  (_) => throw UnimplementedError('OpenVideo'),
);

final Provider<VideoConverter?> videoConverterProvider = Provider((_) => null);

final NotifierProvider<VideoNotifier, VideoState> videoProvider =
    NotifierProvider(VideoNotifier.new);

@immutable
class VideoState {
  const new({this.file, this.clip, this.volume = 1, this.isMuted = false});

  final String? file;
  final VideoClip? clip;
  final double volume;
  final bool isMuted;

  double get heardVolume => isMuted ? 0 : volume;

  VideoState showing(String? file, [VideoClip? clip]) =>
      VideoState(file: file, clip: clip, volume: volume, isMuted: isMuted);

  VideoState sounding({required double volume, required bool isMuted}) =>
      VideoState(file: file, clip: clip, volume: volume, isMuted: isMuted);
}

class VideoNotifier extends Notifier<VideoState> {
  static const _beforeTheEnd = Duration(milliseconds: 250);

  VideoClip? _clip;
  ({String file, VideoClip clip})? _ready;
  bool _isHeld = false;

  @override
  VideoState build() {
    ref
      ..listen(projectionProvider, _onGeneralChange)
      ..listen(apartOutputsProvider, _onApartChange)
      ..onDispose(() {
        _clip?.moment.removeListener(_onMoment);
        disposeAfterFrame(_clip);
        forget();
      });
    return const VideoState();
  }

  Future<bool> canOpen(String file) async {
    final clip = await _open(file);
    disposeAfterFrame(clip);
    return clip != null;
  }

  Future<bool> prepare(String file) async {
    if (state.file == file && _clip != null) return true;
    final clip = await _open(file);
    if (clip == null) return false;
    if (!ref.mounted) {
      disposeAfterFrame(clip);
      return false;
    }
    forget();
    _ready = (file: file, clip: clip);
    return true;
  }

  void forget() {
    disposeAfterFrame(_ready?.clip);
    _ready = null;
  }

  void toggle() {
    final clip = _clip;
    if (clip == null) return;
    if (!_isShown) {
      _isHeld = true;
      ref
          .read(projectionProvider.notifier)
          .toggleMode(ref.read(projectionProvider).mode);
      return;
    }
    (clip.moment.value.isPlaying ? clip.pause() : clip.play()).ignore();
  }

  void seekBy(Duration step) {
    final moment = _clip?.moment.value;
    if (moment != null) seekTo(moment.position + step);
  }

  void seekTo(Duration position) {
    final clip = _clip;
    if (clip == null) return;
    final last = clip.moment.value.duration - _beforeTheEnd;
    final target = position > last ? last : position;
    clip.seekTo(target.isNegative ? Duration.zero : target).ignore();
  }

  void restart() {
    seekTo(Duration.zero);
    if (_isShown) _clip?.play().ignore();
  }

  void changeVolume(double volume) => _sound(volume: volume, isMuted: false);

  void toggleMute() => _sound(volume: state.volume, isMuted: !state.isMuted);

  void _sound({required double volume, required bool isMuted}) {
    state = state.sounding(volume: volume, isMuted: isMuted);
    _clip?.setVolume(state.heardVolume).ignore();
  }

  void _onGeneralChange(ProjectionState? before, ProjectionState after) {
    final file = after.liveFragment?.video;
    if (file != null && file != before?.liveFragment?.video) {
      _releaseOthers(file);
    }
    _update();
  }

  void _onApartChange(
    Map<String, ApartOutput>? before,
    Map<String, ApartOutput> after,
  ) {
    final file = after.entries
        .where((entry) => _videoOf(entry.value) != _videoOf(before?[entry.key]))
        .map((entry) => _videoOf(entry.value))
        .nonNulls
        .firstOrNull;
    if (file != null) {
      final general = ref.read(projectionProvider).liveFragment?.video;
      if (general != null && general != file) {
        ref.read(projectionProvider.notifier).clear();
      }
      _releaseOthers(file);
    }
    _update();
  }

  void _releaseOthers(String file) {
    for (final MapEntry(key: id, value: apart)
        in ref.read(apartOutputsProvider).entries) {
      final other = _videoOf(apart);
      if (other != null && other != file) {
        ref.read(apartOutputsProvider.notifier).release(id);
      }
    }
  }

  String? _videoOf(ApartOutput? apart) => apart?.projection.liveFragment?.video;

  void _update() {
    final wanted =
        ref.read(projectionProvider).liveFragment?.video ??
        ref
            .read(apartOutputsProvider)
            .values
            .map(_videoOf)
            .nonNulls
            .firstOrNull;
    if (wanted == state.file) {
      _holdWhileHidden();
    } else {
      _change(wanted);
    }
  }

  bool get _isShown {
    final general = ref.read(projectionProvider);
    return (general.mode == ProjectionMode.normal &&
            general.liveFragment?.video == state.file) ||
        ref
            .read(apartOutputsProvider)
            .values
            .any((apart) => _videoOf(apart) == state.file);
  }

  void _holdWhileHidden() {
    final clip = _clip;
    if (clip == null) return;
    if (_isShown) {
      if (_isHeld) clip.play().ignore();
      _isHeld = false;
    } else if (clip.moment.value.isPlaying) {
      _isHeld = true;
      clip.pause().ignore();
    }
  }

  void _change(String? file) {
    final previous = _clip;
    previous?.moment.removeListener(_onMoment);
    previous?.pause().ignore();
    _clip = null;
    _isHeld = false;
    state = state.showing(file);
    disposeAfterFrame(previous);
    if (file == null) return;
    final ready = _ready;
    if (ready != null && ready.file == file) {
      _ready = null;
      _start(file, ready.clip);
    } else {
      forget();
      unawaited(_load(file));
    }
  }

  Future<void> _load(String file) async {
    final clip = await _open(file);
    final isWanted = ref.mounted && state.file == file && _clip == null;
    if (!isWanted) return disposeAfterFrame(clip);
    if (clip == null) return _finish(file);
    _start(file, clip);
  }

  void _start(String file, VideoClip clip) {
    _clip = clip;
    clip.moment.addListener(_onMoment);
    state = state.showing(file, clip);
    clip.setVolume(state.heardVolume).ignore();
    if (_isShown) {
      clip.play().ignore();
    } else {
      _isHeld = true;
    }
  }

  void _onMoment() {
    final file = state.file;
    final hasEnded = _clip?.moment.value.hasEnded ?? false;
    if (hasEnded && file != null) _finish(file);
  }

  void _finish(String file) {
    final aparts = ref.read(apartOutputsProvider.notifier);
    for (final MapEntry(key: id, value: apart)
        in ref.read(apartOutputsProvider).entries) {
      if (_videoOf(apart) == file) aparts.clear(id);
    }
    if (ref.read(projectionProvider).liveFragment?.video == file) {
      ref.read(projectionProvider.notifier).clear();
    }
  }

  Future<VideoClip?> _open(String file) async {
    try {
      await ref.read(assetFolderProvider.notifier).ready;
      if (!ref.mounted) return null;
      final address = await ref.read(assetStoreProvider).locate(file);
      if (address == null || !ref.mounted) return null;
      return await ref.read(openVideoProvider)(address);
    } on Object {
      return null;
    }
  }
}
