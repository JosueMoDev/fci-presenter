import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/inset_box.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/question_dialog.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/songs/song_providers.dart';

Future<String?> showSongImport(BuildContext context, SongImport songs) =>
    showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SongImportDialog(songs: songs),
    );

class SongImportDialog extends ConsumerStatefulWidget {
  const new({required this.songs, super.key});

  final SongImport songs;

  @override
  ConsumerState<SongImportDialog> createState() => _SongImportDialogState();
}

class _SongImportDialogState extends ConsumerState<SongImportDialog> {
  static const double _maxListHeight = 220;

  bool _isSaving = false;
  bool _hasFailed = false;

  int get _count => widget.songs.newSongs.length;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: QuestionDialog(
        key: const ValueKey('song-import'),
        icon: LineIcons.import,
        title: 'Importar canciones',
        detail: switch (_count) {
          0 => 'No hay canciones nuevas.',
          1 => '1 canción nueva.',
          _ => '$_count canciones nuevas.',
        },
        content: _summary(),
        actions: _count == 0
            ? [
                FilledButton(
                  autofocus: true,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ]
            : [
                OutlinedButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  autofocus: true,
                  onPressed: _isSaving ? null : () => unawaited(_save()),
                  child: const Text('Importar'),
                ),
              ],
      ),
    );
  }

  Widget _summary() {
    final SongImport(:knownCount, :unreadable) = widget.songs;
    final notes = [
      if (knownCount > 0)
        Text(
          knownCount == 1
              ? '1 ya está en tu biblioteca. No se cambia.'
              : '$knownCount ya están en tu biblioteca. No se cambian.',
        ),
      if (unreadable.isNotEmpty) ...[
        Text(
          unreadable.length == 1
              ? '1 no se puede leer:'
              : '${unreadable.length} no se pueden leer:',
        ),
        _problems(unreadable),
      ],
      if (knownCount == 0 && unreadable.isEmpty)
        const Text('Se agregan a tu biblioteca. Las que ya tienes no cambian.'),
      if (_hasFailed)
        const Text('No se pudieron guardar. Tu biblioteca quedó como estaba.'),
      if (_isSaving) const LinearProgressIndicator(),
    ];
    return InsetBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: notes,
      ),
    );
  }

  Widget _problems(List<UnreadableSong> unreadable) => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: _maxListHeight),
    child: ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: unreadable.length,
      itemBuilder: (context, index) {
        final (:name, :problem) = unreadable[index];
        return Text(
          '$name: ${_reasonOf(problem)}',
          style: TextStyle(color: context.palette.mutedText),
        );
      },
    ),
  );

  String _reasonOf(SongFileProblem problem) => switch (problem) {
    SongFileProblem.missingId => 'le falta el identificador',
    SongFileProblem.missingTitle => 'le falta el título',
    SongFileProblem.missingLyrics => 'le falta la letra',
    SongFileProblem.invalid => 'sus datos no tienen el formato correcto',
  };

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _hasFailed = false;
    });
    try {
      await ref.read(songRepositoryProvider).addAll(widget.songs.newSongs);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _hasFailed = true;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(
      _count == 1
          ? 'Se importó 1 canción.'
          : 'Se importaron $_count canciones.',
    );
  }
}
