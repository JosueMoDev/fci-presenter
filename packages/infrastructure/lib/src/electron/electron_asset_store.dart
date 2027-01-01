import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:infrastructure/src/electron/shell_request.dart';

typedef ReadImage = Future<Uint8List?> Function(String name);

class ElectronAssetStore implements AssetStore {
  new({
    required this._request,
    required this._access,
    required this._readImage,
    required this._copyProgress,
  });

  static const int _partSize = 3 * 1024 * 1024;
  static const _imagesPath = '__images';

  final ShellRequest _request;
  final LocationAccess _access;
  final ReadImage _readImage;
  final Stream<double> _copyProgress;

  @override
  Future<AssetFolderStatus> inspect(AssetLocation? location) =>
      _statusFrom('images.inspect', location);

  @override
  Future<AssetFolderStatus> open(AssetLocation? location) =>
      _statusFrom('images.open', location);

  @override
  Future<AssetCopy?> copy({
    required AssetLocation? from,
    required AssetLocation? to,
    required void Function(double progress) onProgress,
  }) async {
    final source = await _access.open(from);
    final target = await _access.open(to);
    if (source == null || target == null) return null;
    final progress = _copyProgress.listen(onProgress);
    try {
      return _copyFromJson(
        await _request('images.copy', {
          'from': _locationToJson(source),
          'to': _locationToJson(target),
        }),
      );
    } finally {
      await progress.cancel();
    }
  }

  @override
  Future<void> undo(AssetCopy copy) =>
      _request('images.undo', _copyToJson(copy));

  @override
  Future<bool> removeOriginals(AssetCopy copy) async =>
      await _request('images.removeOriginals', _copyToJson(copy)) == true;

  @override
  Future<List<StoredImage>?> images() async =>
      switch (await _request('images.list')) {
        final List<Object?> names => [
          for (final name in names.whereType<String>())
            StoredImage(name: name, path: name),
        ],
        _ => null,
      };

  @override
  Future<Uint8List?> read(String name) => _readImage(name);

  @override
  Future<Uri?> locate(String name) async =>
      Uri.base.resolve('/$_imagesPath/${Uri.encodeComponent(name)}');

  @override
  Future<String?> add(String path) async =>
      switch (await _request('images.add', path.split('/').last)) {
        final String name => name,
        _ => null,
      };

  @override
  Future<bool> save(String name, Uint8List bytes) =>
      saveParts(name, Stream.value(bytes));

  @override
  Future<bool> saveParts(String name, Stream<Uint8List> parts) async {
    var isFirst = true;
    try {
      await for (final part in parts) {
        for (var start = 0; start < part.length; start += _partSize) {
          final end = min(start + _partSize, part.length);
          final isSaved = await _request('images.append', {
            'name': name,
            'data': base64Encode(Uint8List.sublistView(part, start, end)),
            'isFirst': isFirst,
          });
          if (isSaved != true) return false;
          isFirst = false;
        }
      }
      return !isFirst;
    } on Object {
      if (!isFirst) await delete(name);
      return false;
    }
  }

  @override
  Future<bool> delete(String name) async =>
      await _request('images.delete', name) == true;

  Future<AssetFolderStatus> _statusFrom(
    String request,
    AssetLocation? location,
  ) async {
    final opened = await _access.open(location);
    if (opened == null) return AssetFolderStatus(path: location?.folder ?? '');
    final status = await _request(request, _locationToJson(opened));
    return switch (status) {
      {
        'path': final String path,
        'imageCount': final int imageCount,
        'fileCount': final int fileCount,
      } =>
        AssetFolderStatus(
          path: path,
          imageCount: imageCount,
          fileCount: fileCount,
        ),
      _ => AssetFolderStatus(path: opened.folder),
    };
  }

  Map<String, Object?> _locationToJson(AssetLocation location) => {
    'path': location.path,
    'folder': location.folder,
  };

  Map<String, Object?> _copyToJson(AssetCopy copy) => {
    'from': copy.from,
    'to': copy.to,
    'newNames': copy.newNames,
    'created': copy.created,
    'createdFolders': copy.createdFolders,
    'removableFolders': copy.removableFolders,
    'hasSubfolders': copy.hasSubfolders,
  };

  AssetCopy? _copyFromJson(Object? json) => switch (json) {
    {
      'from': final String from,
      'to': final String to,
      'newNames': final Map<String, Object?> newNames,
      'created': final List<Object?> created,
      'createdFolders': final List<Object?> createdFolders,
      'removableFolders': final List<Object?> removableFolders,
      'hasSubfolders': final bool hasSubfolders,
    } =>
      AssetCopy(
        from: from,
        to: to,
        newNames: newNames.cast<String, String>(),
        created: created.cast<String>(),
        createdFolders: createdFolders.cast<String>(),
        removableFolders: removableFolders.cast<String>(),
        hasSubfolders: hasSubfolders,
      ),
    _ => null,
  };
}
