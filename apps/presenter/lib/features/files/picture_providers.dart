import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/output/picture_cache.dart';
import 'package:presenter/output/picture_codec.dart';
import 'package:presenter/output/picture_loader.dart';

const _smallest = ui.Size(1280, 720);
const _largest = ui.Size(3840, 2160);
const _thumbnail = ui.Size(480, 270);
const _thumbnailCount = 60;

final Provider<PdfReader> pdfReaderProvider = Provider(
  (_) => throw UnimplementedError('PdfReader'),
);

final Provider<PictureCodec> pictureCodecProvider = Provider(
  (_) => const PictureCodec(),
);

final Provider<PickImages> pickFilesProvider = Provider(
  (_) =>
      () => openFiles(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'PDF, imágenes y video',
            extensions: ['pdf', 'jpg', 'jpeg', 'png', 'mp4', 'mov', 'm4v'],
            uniformTypeIdentifiers: [
              'com.adobe.pdf',
              'public.jpeg',
              'public.png',
              'public.mpeg-4',
              'com.apple.quicktime-movie',
              'com.apple.m4v-video',
            ],
          ),
        ],
        confirmButtonText: 'Agregar',
      ),
);

final Provider<ui.Size> pictureSizeProvider = Provider((ref) {
  final (width, height) = ref.watch(
    outputsProvider.select(
      (outputs) => (
        outputs.connected.fold(0, (most, output) => max(most, output.width)),
        outputs.connected.fold(0, (most, output) => max(most, output.height)),
      ),
    ),
  );
  return ui.Size(
    width.toDouble().clamp(_smallest.width, _largest.width),
    height.toDouble().clamp(_smallest.height, _largest.height),
  );
});

final Provider<PictureCache> pictureCacheProvider = Provider(
  (ref) => _cacheFor(ref, () {
    ref.listen(pictureSizeProvider, (_, _) => ref.invalidateSelf());
    return ref.read(pictureSizeProvider);
  }),
);

final Provider<PictureCache> thumbnailCacheProvider = Provider(
  (ref) => _cacheFor(ref, () => _thumbnail, capacity: _thumbnailCount),
);

PictureCache _cacheFor(Ref ref, ui.Size Function() sizeOf, {int? capacity}) {
  PictureLoader? loader;
  ui.Size? size;
  Future<ui.Image?> load(Picture picture) async {
    await ref.read(assetFolderProvider.notifier).ready;
    if (!ref.mounted) return null;
    final opened = loader ??= PictureLoader(
      read: ref.read(assetStoreProvider).read,
      reader: ref.read(pdfReaderProvider),
      codec: ref.read(pictureCodecProvider),
    );
    return await opened.load(picture, size ??= sizeOf());
  }

  final cache = capacity == null
      ? PictureCache(load: load)
      : PictureCache(load: load, capacity: capacity);
  ref.onDispose(() {
    cache.dispose();
    unawaited(loader?.dispose());
  });
  return cache;
}
