import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/song_backgrounds/widgets/song_background_dialog.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_background.dart';
import 'package:presenter/output/output_motion.dart';

class SongBackgroundButton extends ConsumerWidget {
  const new({required this.song, super.key});

  static const _sampleSize = Size(28, 18);
  static const _sampleRadius = BorderRadius.all(Radius.circular(4));

  final ProjectableContent song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songId = song.origin.id;
    final hasOwn = ref.watch(
      songBackgroundsProvider.select((it) => it.containsKey(songId)),
    );
    return Tooltip(
      message: 'Fondo de la canción',
      child: OutlinedButton.icon(
        key: const ValueKey('song-background'),
        onPressed: () => unawaited(
          showSongBackground(context, songId: songId, title: song.title),
        ),
        icon: hasOwn
            ? _sample(ref, songId)
            : const LineIcon(LineIcons.image, size: 18),
        label: const Text('Fondos'),
      ),
    );
  }

  Widget _sample(WidgetRef ref, String songId) {
    final shown = ref.watch(shownBackgroundProvider(songId));
    final style = ref.watch(outputBackgroundProvider);
    return ClipRRect(
      borderRadius: _sampleRadius,
      child: SizedBox.fromSize(
        size: _sampleSize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            OutputBackground(style: style, image: shown.image),
            if (shown.motion case final motion?)
              OutputMotion(
                motion: motion.motion,
                tempo: motion.tempo,
                style: style,
                isOverImage: shown.image != null,
                isAnimated: false,
              ),
          ],
        ),
      ),
    );
  }
}
