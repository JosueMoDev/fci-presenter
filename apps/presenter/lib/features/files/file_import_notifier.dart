import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

typedef FileImport = ({bool isBusy, List<RejectedFile> rejected});

final NotifierProvider<FileImportNotifier, FileImport> fileImportProvider =
    NotifierProvider(FileImportNotifier.new);

class FileImportNotifier extends Notifier<FileImport> {
  static const _testSize = ui.Size(64, 64);
  static const FileImport _idle = (isBusy: false, rejected: []);

  @override
  FileImport build() => _idle;

  Future<void> add(List<XFile> files) async {
    if (files.isEmpty || state.isBusy) return;
    state = (isBusy: true, rejected: const []);
    await ref.read(assetFolderProvider.notifier).ready;
    final added =
        await AddFiles(
          store: ref.read(assetStoreProvider),
          reader: ref.read(pdfReaderProvider),
          canOpenImage: _canOpen,
        )([
          for (final file in files)
            IncomingFile(name: file.name, read: file.readAsBytes),
        ]);
    if (!ref.mounted) return;
    for (final content in added.contents) {
      await ref.read(servicePlanProvider.notifier).add(content);
    }
    state = (isBusy: false, rejected: added.rejected);
  }

  void dismiss() => state = _idle;

  Future<bool> _canOpen(Uint8List bytes) async {
    try {
      final image = await ref
          .read(pictureCodecProvider)
          .decode(bytes, _testSize);
      image?.dispose();
      return image != null;
    } on Object {
      return false;
    }
  }
}
