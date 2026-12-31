import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/video/video_notifier.dart';
import 'package:presenter/features/video/widgets/video_seek_bar.dart';
import 'package:presenter/output/output_video.dart';
import 'package:presenter/output/video_clip.dart';

const videoStep = Duration(seconds: 10);

class VideoPlayerBar extends ConsumerWidget {
  const new({super.key});

  static const _viewSize = Size(142, 80);
  static const double _volumeWidth = 110;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final video = ref.watch(videoProvider);
    final clip = video.clip;
    if (clip == null) return const SizedBox.shrink();
    final player = ref.read(videoProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.medium,
        0,
        Spacing.medium,
        Spacing.small,
      ),
      child: Row(
        spacing: Spacing.small,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Spacing.small),
            child: SizedBox.fromSize(
              size: _viewSize,
              child: OutputVideo(key: ObjectKey(clip), clip: clip),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buttons(player, clip, video),
                VideoSeekBar(clip: clip, onSeek: player.seekTo),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttons(VideoNotifier player, VideoClip clip, VideoState video) =>
      Row(
        children: [
          _button(LineIcons.toStart, 'Volver al inicio', player.restart),
          _button(
            LineIcons.rewind,
            'Atrasar 10 segundos (←)',
            () => player.seekBy(-videoStep),
          ),
          ValueListenableBuilder(
            valueListenable: clip.moment,
            builder: (_, moment, _) => moment.isPlaying
                ? _button(LineIcons.pause, 'Pausar (Espacio)', player.toggle)
                : _button(LineIcons.play, 'Seguir (Espacio)', player.toggle),
          ),
          _button(
            LineIcons.fastForward,
            'Adelantar 10 segundos (→)',
            () => player.seekBy(videoStep),
          ),
          const Spacer(),
          _button(
            video.isMuted ? LineIcons.volumeOff : LineIcons.volume,
            video.isMuted ? 'Devolver el sonido' : 'Quitar el sonido',
            player.toggleMute,
          ),
          SizedBox(
            width: _volumeWidth,
            child: Slider(
              key: const ValueKey('video-volume'),
              value: video.heardVolume,
              semanticFormatterCallback: (value) =>
                  'Volumen ${(value * 100).round()} %',
              onChanged: player.changeVolume,
            ),
          ),
        ],
      );

  Widget _button(LineIcons icon, String label, VoidCallback onPressed) =>
      IconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: LineIcon(icon, size: 20),
      );
}
