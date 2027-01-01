import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/image_rotation_notifier.dart';
import 'package:presenter/features/themes/live_song.dart';

final NotifierProviderFamily<BackgroundImageNotifier, BackgroundImage?, String>
songImageProvider = NotifierProvider.autoDispose.family(
  (_) => BackgroundImageNotifier(),
);

final NotifierProviderFamily<SongRotationNotifier, BackgroundGroup?, String>
songRotationProvider = NotifierProvider.autoDispose.family(
  SongRotationNotifier.new,
);

class SongRotationNotifier extends ImageRotationNotifier {
  new(this.songId);

  final String songId;
  Set<String?> _lines = const {};

  @override
  NotifierProvider<BackgroundImageNotifier, BackgroundImage?>
  get imageProvider => songImageProvider(songId);

  @override
  bool get isHeld => _lines.isEmpty;

  @override
  BackgroundGroup? build() {
    final background = ref.watch(
      songBackgroundsProvider.select((backgrounds) => backgrounds[songId]),
    );
    ref
      ..listen(imageProvider, (_, _) {})
      ..listen(projectionProvider, (_, _) => _follow())
      ..listen(apartOutputsProvider, (_, _) => _follow())
      ..onDispose(cancelTurns);
    _lines = _liveLines();
    if (background is! SongImages) return null;
    unawaited(Future.microtask(() => _show(background.group)));
    return background.group;
  }

  Future<void> _show(BackgroundGroup group) async {
    if (!ref.mounted || await use(group) || !ref.mounted) return;
    await ref.read(imageProvider.notifier).restore(group.images.first);
  }

  void _follow() {
    final before = _lines;
    final after = _liveLines();
    _lines = after;
    final pace = state?.pace;
    if (pace == null || isChoosing) return;
    if (pace == BackgroundPace.eachLine &&
        before.isNotEmpty &&
        after.difference(before).isNotEmpty) {
      unawaited(advance());
    } else if (before.isEmpty != after.isEmpty) {
      restartTurn();
    }
  }

  Set<String?> _liveLines() => {
    for (final projection in [
      ref.read(projectionProvider),
      for (final apart in ref.read(apartOutputsProvider).values)
        apart.projection,
    ])
      if (liveSongIn(projection)?.id == songId) projection.liveFragment?.id,
  };
}
