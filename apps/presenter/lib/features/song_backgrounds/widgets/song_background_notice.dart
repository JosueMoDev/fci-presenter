import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/song_backgrounds/song_rotation_notifier.dart';

class SongBackgroundNotice extends ConsumerWidget {
  const new({required this.songId, super.key});

  final String songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMissing = ref.watch(
      songImageProvider(songId).select((chosen) => chosen?.isMissing ?? false),
    );
    if (!isMissing) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.medium,
        0,
        Spacing.medium,
        Spacing.medium,
      ),
      child: Semantics(
        liveRegion: true,
        child: const Text(
          'No se pudo abrir el fondo de esta canción. '
          'Se usa el fondo general.',
        ),
      ),
    );
  }
}
