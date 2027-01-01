import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/themes/image_decoder.dart';

final AsyncNotifierProvider<ImageGalleryNotifier, List<StoredImage>?>
imageGalleryProvider = AsyncNotifierProvider.autoDispose(
  ImageGalleryNotifier.new,
);

class ImageGalleryNotifier extends AsyncNotifier<List<StoredImage>?> {
  AssetStore get _store => ref.read(assetStoreProvider);

  @override
  Future<List<StoredImage>?> build() async {
    await ref.read(assetFolderProvider.notifier).ready;
    return await _store.images();
  }

  Future<List<String>> add(List<XFile> files) async {
    final rejected = <String>[];
    for (final file in files) {
      final isAdded =
          await _isReadable(file) && await _store.add(file.path) != null;
      if (!isAdded) rejected.add(file.name);
    }
    await _refresh();
    return rejected;
  }

  Future<bool> delete(StoredImage image) async {
    final isDeleted = await _store.delete(image.name);
    await _refresh();
    return isDeleted;
  }

  Future<bool> _isReadable(XFile file) async {
    try {
      final image = await ref.read(decodeImageProvider)(
        await file.readAsBytes(),
      );
      image?.dispose();
      return image != null;
    } on Exception {
      return false;
    }
  }

  Future<void> _refresh() async {
    final images = await _store.images();
    if (!ref.mounted) return;
    state = AsyncData(images);
    ref.invalidate(assetFolderStatusProvider);
  }
}
