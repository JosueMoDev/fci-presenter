import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_providers.dart';

typedef ReadSongImport = Future<SongImport?> Function(
  Uint8List bytes,
  List<Song> library,
);

final Provider<PickImages> pickSongFileProvider = Provider(
  (_) =>
      () async => [
        ?await openFile(
          acceptedTypeGroups: const [
            XTypeGroup(
              label: 'Canciones',
              extensions: ['json'],
              uniformTypeIdentifiers: ['public.json'],
            ),
          ],
          confirmButtonText: 'Abrir',
        ),
      ],
);

final Provider<ReadSongImport> readSongImportProvider = Provider(
  (_) =>
      (bytes, library) => compute(_read, (bytes, library)),
);

SongImport? _read((Uint8List, List<Song>) message) =>
    SongImport.tryRead(message.$1, library: message.$2);
