import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/announcements/day_text.dart';
import 'package:presenter/features/editor/content_editor.dart';
import 'package:presenter/features/editor/saved_content.dart';

Future<void> showAnnouncementEditor(
  BuildContext context, {
  Announcement? announcement,
  bool isCopy = false,
}) => showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) =>
      AnnouncementEditor(announcement: announcement, isCopy: isCopy),
);

class AnnouncementEditor extends ConsumerStatefulWidget {
  const new({this.announcement, this.isCopy = false, super.key});

  final Announcement? announcement;
  final bool isCopy;

  @override
  ConsumerState<AnnouncementEditor> createState() => _AnnouncementEditorState();
}

class _AnnouncementEditorState extends ConsumerState<AnnouncementEditor> {
  late final _title = TextEditingController(
    text: widget.isCopy
        ? '${widget.announcement?.title} (copia)'
        : widget.announcement?.title,
  );
  late final _lastDay = TextEditingController(text: _initialLastDay);
  late final _text = TextEditingController(text: widget.announcement?.text);

  late final List<TextEditingController> _controllers = [
    _title,
    _lastDay,
    _text,
  ];

  String get _initialLastDay {
    final expiresOn = widget.announcement?.expiresOn;
    return expiresOn == null ? '' : dayText(expiresOn);
  }

  String get _heading {
    if (widget.isCopy) return 'Duplicar anuncio';
    return widget.announcement == null ? 'Nuevo anuncio' : 'Editar anuncio';
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ContentEditor(
    heading: _heading,
    textLabel: 'Texto',
    textController: _text,
    controllers: _controllers,
    onSave: _save,
    details: [
      TextField(
        key: const ValueKey('editor-title'),
        controller: _title,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Título'),
      ),
      TextField(
        key: const ValueKey('editor-last-day'),
        controller: _lastDay,
        decoration: const InputDecoration(
          labelText: 'Vigente hasta (opcional)',
          hintText: 'dd/mm/aaaa',
        ),
      ),
    ],
  );

  Future<String?> _save() async {
    final lastDay = parseDay(_lastDay.text);
    if (lastDay == null && _lastDay.text.trim().isNotEmpty) {
      return 'Escribe la fecha así: 31/12/2027.';
    }
    final result =
        await SaveAnnouncement(ref.read(announcementRepositoryProvider))(
          id: widget.isCopy ? null : widget.announcement?.id,
          title: _title.text,
          text: _text.text,
          expiresOn: lastDay,
          kind: widget.announcement?.kind ?? AnnouncementKind.notice,
        );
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
