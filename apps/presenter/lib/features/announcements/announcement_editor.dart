import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/editor/content_editor.dart';
import 'package:presenter/features/editor/saved_content.dart';

Future<void> showAnnouncementEditor(
  BuildContext context,
  Announcement announcement,
) => showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => AnnouncementEditor(announcement: announcement),
);

class AnnouncementEditor extends ConsumerStatefulWidget {
  const new({required this.announcement, super.key});

  final Announcement announcement;

  @override
  ConsumerState<AnnouncementEditor> createState() => _AnnouncementEditorState();
}

class _AnnouncementEditorState extends ConsumerState<AnnouncementEditor> {
  late final _text = TextEditingController(text: widget.announcement.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ContentEditor(
    heading: 'Editar anuncio',
    textLabel: 'Texto',
    textController: _text,
    controllers: [_text],
    onSave: _save,
  );

  Future<String?> _save() async {
    final result = await SaveAnnouncement(
      ref.read(announcementRepositoryProvider),
    )(id: widget.announcement.id, text: _text.text);
    switch (result) {
      case Success(:final value):
        if (mounted) openSavedContent(ref, value.toProjectable());
        return null;
      case Failure(:final reason):
        return saveFailureMessage(
          reason,
          missingText: 'Escribe el texto del anuncio.',
        );
    }
  }
}
