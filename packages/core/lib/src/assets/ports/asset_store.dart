import 'dart:typed_data';

import 'package:core/src/assets/domain/asset_copy.dart';
import 'package:core/src/assets/domain/asset_folder_status.dart';
import 'package:core/src/assets/domain/asset_location.dart';
import 'package:core/src/assets/domain/stored_image.dart';

abstract interface class AssetStore {
  Future<AssetFolderStatus> inspect(AssetLocation? location);

  Future<AssetFolderStatus> open(AssetLocation? location);

  Future<AssetCopy?> copy({
    required AssetLocation? from,
    required AssetLocation? to,
    required void Function(double progress) onProgress,
  });

  Future<void> undo(AssetCopy copy);

  Future<bool> removeOriginals(AssetCopy copy);

  Future<List<StoredImage>?> images();

  Future<Uint8List?> read(String name);

  Future<Uri?> locate(String name);

  Future<String?> add(String path);

  Future<bool> save(String name, Uint8List bytes);

  Future<bool> saveParts(String name, Stream<Uint8List> parts);

  Future<bool> delete(String name);
}
