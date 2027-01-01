import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/editor/content_editor.dart';
import 'package:presenter/features/editor/saved_content.dart';
import 'package:presenter/features/song_backgrounds/widgets/song_background_dialog.dart';
import 'package:presenter/features/songs/song_providers.dart';

Future<void> showSongEditor(BuildContext context, {Song? song}) async {
  Song? created;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        SongEditor(song: song, onCreated: (saved) => created = saved),
  );
  if (created case final created? when context.mounted) {
    await showSongBackground(context, songId: created.id, title: created.title);
  }
}

class SongEditor extends ConsumerStatefulWidget {
  const new({required this.onCreated, this.song, super.key});

  final Song? song;
  final ValueChanged<Song> onCreated;

  @override
  ConsumerState<SongEditor> createState() => _SongEditorState();
}

class _SongEditorState extends ConsumerState<SongEditor> {
  late final _title = TextEditingController(text: widget.song?.title);
  late final TextEditingController _artists = _namesController(
    widget.song?.artists,
  );
  late final TextEditingController _genres = _namesController(
    widget.song?.genres,
  );
  late final TextEditingController _topics = _namesController(
    widget.song?.topics,
  );
  late final _lyrics = TextEditingController(text: widget.song?.lyrics);

  late final List<TextEditingController> _controllers = [
    _title,
    _artists,
    _genres,
    _topics,
    _lyrics,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ContentEditor(
    heading: widget.song == null ? 'Nueva canción' : 'Editar canción',
    textLabel: 'Letra',
    textController: _lyrics,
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
        key: const ValueKey('editor-artists'),
        controller: _artists,
        decoration: const InputDecoration(
          labelText: 'Artista',
          hintText: 'Si son varios, sepáralos con comas',
        ),
      ),
      Row(
        spacing: Spacing.medium,
        children: [
          Expanded(
            child: TextField(
              controller: _genres,
              decoration: const InputDecoration(labelText: 'Género (opcional)'),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _topics,
              decoration: const InputDecoration(labelText: 'Temas (opcional)'),
            ),
          ),
        ],
      ),
    ],
  );

  Future<String?> _save() async {
    final result = await SaveSong(ref.read(songRepositoryProvider))(
      id: widget.song?.id,
      title: _title.text,
      lyrics: _lyrics.text,
      artists: _artists.text.split(','),
      genres: _genres.text.split(','),
      topics: _topics.text.split(','),
    );
    switch (result) {
      case Success(:final value):
        if (mounted) {
          ref.invalidate(songProvider(value.id));
          openSavedContent(ref, value.toProjectable());
          if (widget.song == null) widget.onCreated(value);
        }
        return null;
      case Failure(:final reason):
        return saveFailureMessage(
          reason,
          missingText: 'Escribe o pega la letra.',
        );
    }
  }

  TextEditingController _namesController(List<String>? names) =>
      TextEditingController(text: names?.join(', '));
}
