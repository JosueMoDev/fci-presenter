import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/announcements/announcement_editor.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/songs/song_editor.dart';
import 'package:presenter/features/songs/song_providers.dart';

class ContentActions extends ConsumerWidget {
  const new({required this.origin, super.key});

  final ContentOrigin origin;

  bool get _isAnnouncement => origin.module == Announcement.module;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: Spacing.small,
    children: [
      if (_isAnnouncement)
        OutlinedButton(
          onPressed: () => _editAnnouncement(context, ref, isCopy: true),
          child: const Text('Duplicar'),
        ),
      OutlinedButton(
        onPressed: () => _isAnnouncement
            ? _editAnnouncement(context, ref, isCopy: false)
            : _editSong(context, ref),
        child: const Text('Editar'),
      ),
    ],
  );

  Future<void> _editSong(BuildContext context, WidgetRef ref) async {
    final song = await ref.read(songRepositoryProvider).find(origin.id);
    if (song == null || !context.mounted) return;
    await showSongEditor(context, song: song);
  }

  Future<void> _editAnnouncement(
    BuildContext context,
    WidgetRef ref, {
    required bool isCopy,
  }) async {
    final announcement = await ref
        .read(announcementRepositoryProvider)
        .find(origin.id);
    if (announcement == null || !context.mounted) return;
    await showAnnouncementEditor(
      context,
      announcement: announcement,
      isCopy: isCopy,
    );
  }
}
