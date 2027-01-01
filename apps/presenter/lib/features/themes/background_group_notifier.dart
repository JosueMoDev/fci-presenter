import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/image_rotation_notifier.dart';
import 'package:presenter/features/themes/live_song.dart';

final NotifierProvider<BackgroundGroupNotifier, BackgroundGroup?>
backgroundGroupProvider = NotifierProvider(BackgroundGroupNotifier.new);

class BackgroundGroupNotifier extends ImageRotationNotifier {
  ContentOrigin? _lastSong;

  @override
  NotifierProvider<BackgroundImageNotifier, BackgroundImage?>
  get imageProvider => backgroundImageProvider;

  @override
  bool get isHeld => ref.read(projectionProvider).coversBackground;

  @override
  BackgroundGroup? build() {
    _lastSong = liveSongIn(ref.read(projectionProvider));
    ref
      ..listen(projectionProvider, _follow)
      ..onDispose(cancelTurns);
    return null;
  }

  void _follow(ProjectionState? before, ProjectionState after) {
    final song = liveSongIn(after);
    final isNewSong = song != null && song != _lastSong;
    _lastSong = song ?? _lastSong;
    final group = state;
    if (group == null || isChoosing) return;
    if (isNewSong && group.pace == BackgroundPace.eachSong) {
      unawaited(advance());
    } else if (before?.coversBackground != after.coversBackground) {
      restartTurn();
    }
  }
}
