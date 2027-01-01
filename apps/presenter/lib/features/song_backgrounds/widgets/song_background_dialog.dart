import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/widgets/gallery_frame.dart';
import 'package:presenter/features/assets/widgets/gallery_work.dart';
import 'package:presenter/features/assets/widgets/image_shelf.dart';
import 'package:presenter/features/assets/widgets/pace_picker.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_background_kind.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/song_backgrounds/widgets/general_background_sample.dart';
import 'package:presenter/features/song_backgrounds/widgets/motion_choice.dart';
import 'package:presenter/features/song_backgrounds/widgets/song_background_switch.dart';

Future<void> showSongBackground(
  BuildContext context, {
  required String songId,
  required String title,
}) => showDialog(
  context: context,
  builder: (_) => SongBackgroundDialog(songId: songId, title: title),
);

class SongBackgroundDialog extends ConsumerStatefulWidget {
  const new({required this.songId, required this.title, super.key});

  final String songId;
  final String title;

  @override
  ConsumerState<SongBackgroundDialog> createState() =>
      _SongBackgroundDialogState();
}

class _SongBackgroundDialogState extends ConsumerState<SongBackgroundDialog>
    with GalleryWork {
  static const List<BackgroundPace> _paces = [
    BackgroundPace.halfMinute,
    BackgroundPace.oneMinute,
    BackgroundPace.fiveMinutes,
    BackgroundPace.tenMinutes,
    BackgroundPace.eachLine,
  ];

  late SongBackgroundKind _kind;
  late Tempo _tempo;
  BackgroundMotion? _motion;
  Set<String> _marked = const {};
  BackgroundPace _pace = BackgroundPace.halfMinute;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(songBackgroundsProvider)[widget.songId];
    _kind = SongBackgroundKind.of(saved);
    _tempo = Tempo(startedAt: ref.read(clockTimeProvider)());
    switch (saved) {
      case SongMotion(:final motion):
        _motion = motion.motion;
        _tempo = motion.tempo;
      case SongImages(:final group):
        _marked = group.images.toSet();
        _pace = group.pace;
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => GalleryFrame(
    title: 'Fondo de la canción',
    detail: widget.title,
    children: [
      SongBackgroundSwitch(
        selected: _kind,
        onSelect: (kind) => setState(() => _kind = kind),
      ),
      Expanded(
        child: switch (_kind) {
          SongBackgroundKind.motion => _motions(),
          SongBackgroundKind.media => _media(),
          SongBackgroundKind.none => _none(),
        },
      ),
      ...workStatus,
    ],
  );

  Widget _motions() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      Expanded(
        child: MotionChoice(
          motion: _motion,
          tempo: _tempo,
          onMotion: (motion) => setState(() => _motion = motion),
          onTempo: (tempo) => setState(() => _tempo = tempo),
        ),
      ),
      _actions(
        status: _motion == null ? 'Elige una animación' : '',
        choice: switch (_motion) {
          final motion? => SongBackground.motion(
            MotionBackground(motion: motion, tempo: _tempo),
          ),
          null => null,
        },
        canSave: _motion != null,
      ),
    ],
  );

  Widget _media() => ImageShelf(
    marked: _marked,
    onUse: _toggle,
    onDelete: (image) => unawaited(deleteImage(image)),
    onAdd: isBusy ? null : () => unawaited(addImages()),
    footer: (_, marked) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        if (marked.length > 1)
          PacePicker(
            paces: _paces,
            selected: _pace,
            onSelect: (pace) => setState(() => _pace = pace),
          ),
        _actions(
          status: switch (marked.length) {
            0 => 'Elige una o más',
            1 => '1 elegida',
            final count => '$count elegidas',
          },
          choice: marked.isEmpty
              ? null
              : SongBackground.images(
                  BackgroundGroup(images: marked, pace: _pace),
                ),
          canSave: marked.isNotEmpty,
          extra: OutlinedButton(
            onPressed: isBusy ? null : () => unawaited(addImages()),
            child: const Text('Agregar imágenes'),
          ),
        ),
      ],
    ),
  );

  Widget _none() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      const Expanded(child: GeneralBackgroundSample()),
      _actions(status: '', choice: null, canSave: true),
    ],
  );

  Widget _actions({
    required String status,
    required SongBackground? choice,
    required bool canSave,
    Widget? extra,
  }) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    children: [
      Semantics(liveRegion: true, child: Text(status)),
      Wrap(
        alignment: WrapAlignment.end,
        spacing: Spacing.small,
        runSpacing: Spacing.small,
        children: [
          ?extra,
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const ValueKey('save-song-background'),
            onPressed: canSave && !isBusy
                ? () => unawaited(_save(choice))
                : null,
            child: const Text('Guardar'),
          ),
        ],
      ),
    ],
  );

  void _toggle(StoredImage image) => setState(
    () => _marked = _marked.contains(image.name)
        ? ({..._marked}..remove(image.name))
        : {..._marked, image.name},
  );

  Future<void> _save(SongBackground? choice) => whileBusy(() async {
    final isSaved = await ref
        .read(songBackgroundsProvider.notifier)
        .choose(widget.songId, choice);
    if (!isSaved) return 'No se pudo guardar. Intenta de nuevo.';
    if (mounted) Navigator.of(context).pop();
    return null;
  });
}
