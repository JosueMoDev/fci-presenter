import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_rotation_notifier.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/live_song.dart';

typedef ShownBackground = ({
  ui.Image? image,
  String? imageName,
  bool fades,
  MotionBackground? motion,
});

final ProviderFamily<ShownBackground, String?> shownBackgroundProvider =
    Provider.autoDispose.family((ref, songId) {
      final own = ref.watch(
        songBackgroundsProvider.select((backgrounds) => backgrounds[songId]),
      );
      if (own case SongMotion(:final motion)) {
        return (image: null, imageName: null, fades: true, motion: motion);
      }
      if (songId != null && own is SongImages) {
        ref.watch(songRotationProvider(songId));
        final chosen = ref.watch(songImageProvider(songId));
        if (chosen != null && chosen.image != null) {
          return (
            image: chosen.image,
            imageName: chosen.name,
            fades: true,
            motion: null,
          );
        }
      }
      final general = ref.watch(backgroundImageProvider);
      final fades =
          ref.watch(backgroundGroupProvider.select((it) => it != null)) ||
          ref.watch(songBackgroundsProvider.select((it) => it.isNotEmpty));
      return (
        image: general?.image,
        imageName: general?.image == null ? null : general?.name,
        fades: fades,
        motion: null,
      );
    });

final Provider<Map<String, ShownBackground>> liveSongBackgroundsProvider =
    Provider((ref) {
      final songs = {
        ?ref.watch(projectionProvider.select((it) => liveSongIn(it)?.id)),
        for (final apart in ref.watch(apartOutputsProvider).values)
          ?liveSongIn(apart.projection)?.id,
      };
      return {
        for (final id in songs) id: ref.watch(shownBackgroundProvider(id)),
      };
    });

final Provider<bool> hasBackgroundImageProvider = Provider(
  (ref) =>
      ref.watch(backgroundImageProvider.select((it) => it?.image != null)) ||
      ref
          .watch(liveSongBackgroundsProvider)
          .values
          .any((shown) => shown.image != null),
);

ProviderListenable<ShownBackground> backgroundOf(ProjectionState projection) =>
    shownBackgroundProvider(liveSongIn(projection)?.id);
