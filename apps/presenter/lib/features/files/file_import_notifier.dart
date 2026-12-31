import 'dart:math';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/video/video_notifier.dart';

final NotifierProvider<FileImportNotifier, FileImport> fileImportProvider =
    NotifierProvider(FileImportNotifier.new);

@immutable
class FileImport {
  const new({
    this.isBusy = false,
    this.rejected = const [],
    this.unplayable = const [],
    this.converting = const [],
  });

  final bool isBusy;
  final List<RejectedFile> rejected;
  final List<UnplayableVideo> unplayable;
  final List<UnplayableVideo> converting;

  FileImport copyWith({
    bool? isBusy,
    List<RejectedFile>? rejected,
    List<UnplayableVideo>? unplayable,
    List<UnplayableVideo>? converting,
  }) => FileImport(
    isBusy: isBusy ?? this.isBusy,
    rejected: rejected ?? this.rejected,
    unplayable: unplayable ?? this.unplayable,
    converting: converting ?? this.converting,
  );
}

class FileImportNotifier extends Notifier<FileImport> {
  static const _testSize = ui.Size(64, 64);
  static const int _partSize = 3 * 1024 * 1024;

  bool _isConverting = false;
  bool _isCancelled = false;

  @override
  FileImport build() => const FileImport();

  Future<void> add(List<XFile> files) async {
    if (files.isEmpty || state.isBusy) return;
    state = state.copyWith(isBusy: true, rejected: const []);
    await ref.read(assetFolderProvider.notifier).ready;
    final added =
        await AddFiles(
          store: ref.read(assetStoreProvider),
          reader: ref.read(pdfReaderProvider),
          canOpenImage: _canOpen,
          canOpenVideo: ref.read(videoProvider.notifier).canOpen,
          converter: ref.read(videoConverterProvider),
        )([
          for (final file in files)
            IncomingFile(
              name: file.name,
              read: file.readAsBytes,
              readParts: () => _partsOf(file),
            ),
        ]);
    if (!ref.mounted) return;
    for (final content in added.contents) {
      await ref.read(servicePlanProvider.notifier).add(content);
    }
    state = state.copyWith(
      isBusy: false,
      rejected: added.rejected,
      unplayable: [...state.unplayable, ...added.unplayable],
    );
  }

  void dismiss() => state = state.copyWith(rejected: const []);

  Future<void> discard(UnplayableVideo video) async {
    _answer(video);
    await ref.read(assetStoreProvider).delete(video.file);
  }

  Future<void> convert(UnplayableVideo video) async {
    _answer(video);
    state = state.copyWith(converting: [...state.converting, video]);
    if (_isConverting) return;
    _isConverting = true;
    while (ref.mounted && state.converting.isNotEmpty) {
      await _convertNext(state.converting.first);
    }
    _isConverting = false;
  }

  Future<void> cancelConversion() async {
    _isCancelled = true;
    await ref.read(videoConverterProvider)?.cancel();
  }

  void _answer(UnplayableVideo video) => state = state.copyWith(
    unplayable: [
      for (final other in state.unplayable)
        if (other != video) other,
    ],
  );

  Future<void> _convertNext(UnplayableVideo video) async {
    _isCancelled = false;
    final converter = ref.read(videoConverterProvider);
    final store = ref.read(assetStoreProvider);
    final content = converter == null
        ? null
        : await ConvertVideo(
            store: store,
            converter: converter,
            canOpenVideo: ref.read(videoProvider.notifier).canOpen,
          )(video);
    if (!ref.mounted) return;
    if (_isCancelled) {
      for (final name in ServiceFile.namesIn([?content])) {
        await store.delete(name);
      }
    } else if (content != null) {
      await ref.read(servicePlanProvider.notifier).add(content);
    }
    state = state.copyWith(
      converting: state.converting.skip(1).toList(),
      rejected: [
        ...state.rejected,
        if (content == null && !_isCancelled)
          RejectedFile(name: video.name, reason: FileFailure.notConverted),
      ],
    );
  }

  Stream<Uint8List> _partsOf(XFile file) async* {
    final length = await file.length();
    for (var start = 0; start < length; start += _partSize) {
      yield* file.openRead(start, min(start + _partSize, length));
    }
  }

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
