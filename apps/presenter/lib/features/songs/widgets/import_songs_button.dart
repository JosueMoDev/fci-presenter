import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/songs/song_import_providers.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/songs/widgets/song_import_dialog.dart';

class ImportSongsButton extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ImportSongsButton> createState() => _ImportSongsButtonState();
}

class _ImportSongsButtonState extends ConsumerState<ImportSongsButton> {
  bool _isBusy = false;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    key: const ValueKey('import-songs'),
    onPressed: _isBusy ? null : () => unawaited(_import()),
    icon: const LineIcon(LineIcons.import),
    label: Text(_isBusy ? 'Leyendo…' : 'Importar canciones'),
  );

  Future<void> _import() async {
    setState(() => _isBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    final (:songs, :problem) = await _read();
    if (!mounted) return;
    setState(() => _isBusy = false);
    final message = songs == null
        ? problem
        : await showSongImport(context, songs);
    if (message == null) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<({SongImport? songs, String? problem})> _read() async {
    try {
      final file = (await ref.read(pickSongFileProvider)()).firstOrNull;
      if (file == null || !mounted) return (songs: null, problem: null);
      final bytes = await file.readAsBytes();
      if (!mounted) return (songs: null, problem: null);
      final library = await ref.read(songRepositoryProvider).all();
      if (!mounted) return (songs: null, problem: null);
      final songs = await ref.read(readSongImportProvider)(bytes, library);
      return (
        songs: songs,
        problem: songs == null
            ? '«${file.name}» no es un archivo de canciones de esta app.'
            : null,
      );
    } on Exception {
      return (songs: null, problem: 'No se pudo leer el archivo.');
    }
  }
}
