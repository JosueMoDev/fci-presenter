import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:infrastructure/src/media/file_copies.dart';

class LocalAssetStore implements AssetStore {
  new(this._access);

  static const _extensions = ['.jpg', '.jpeg', '.png'];
  static const _finderFile = '.DS_Store';

  final LocationAccess _access;
  String? _folder;

  @override
  Future<AssetFolderStatus> inspect(AssetLocation? location) async {
    try {
      final opened = await _access.open(location);
      if (opened == null) return _unavailable(location);
      final folder = Directory(opened.folder);
      final isReachable =
          folder.existsSync() || Directory(opened.path).existsSync();
      if (!isReachable) return _unavailable(opened);
      return AssetFolderStatus(
        path: folder.path,
        imageCount: folder.existsSync() ? _imagesIn(folder).length : 0,
        fileCount: folder.existsSync()
            ? _filesIn(folder.listSync(followLinks: false)).length
            : 0,
      );
    } on FileSystemException {
      return _unavailable(location);
    }
  }

  @override
  Future<AssetFolderStatus> open(AssetLocation? location) async {
    _folder = null;
    try {
      final opened = await _access.open(location);
      if (opened == null) return _unavailable(location);
      await _createFolders(opened);
      _folder = opened.folder;
      return await inspect(location);
    } on FileSystemException {
      return _unavailable(location);
    }
  }

  @override
  Future<AssetCopy?> copy({
    required AssetLocation? from,
    required AssetLocation? to,
    required void Function(double progress) onProgress,
  }) async {
    final created = <String>[];
    final createdFolders = <String>[];
    try {
      final source = await _access.open(from);
      final target = await _access.open(to);
      if (source == null || target == null) return null;
      final sourceFolder = Directory(source.folder);
      await _createFolders(target, onCreated: createdFolders.add);
      final targetFolder = Directory(target.folder);
      final hasSource = sourceFolder.existsSync();
      final oldPath = await _realPathOf(sourceFolder);
      final newPath = await _realPathOf(targetFolder);
      if (newPath.startsWith('$oldPath/')) {
        throw FileSystemException('The new folder is inside', newPath);
      }
      final isSame =
          hasSource && FileSystemEntity.identicalSync(oldPath, newPath);
      final entries = isSame || !hasSource
          ? <FileSystemEntity>[]
          : sourceFolder.listSync(followLinks: false);
      final files = _filesIn(entries);
      final newNames = <String, String>{};
      for (final file in files) {
        final copy = await copyWithoutReplacing(
          file,
          targetFolder.path,
          onCreated: (copy) => created.add(copy.path),
        );
        newNames[nameOf(file.path)] = copy.name;
        onProgress(newNames.length / files.length);
      }
      return AssetCopy(
        from: sourceFolder.path,
        to: targetFolder.path,
        newNames: newNames,
        created: created,
        createdFolders: createdFolders,
        removableFolders: [
          if (hasSource && !isSame)
            for (final folder in [sourceFolder.path, sourceFolder.parent.path])
              if (folder.startsWith('${source.path}/')) folder,
        ],
        hasSubfolders: entries.any((entry) => entry is! File),
      );
    } on FileSystemException {
      await _discard(created, createdFolders);
      return null;
    }
  }

  @override
  Future<void> undo(AssetCopy copy) =>
      _discard(copy.created, copy.createdFolders);

  @override
  Future<bool> removeOriginals(AssetCopy copy) async {
    if (copy.hasSubfolders) return false;
    try {
      final originals = {
        for (final MapEntry(key: old, value: name) in copy.newNames.entries)
          File('${copy.from}/$old'): File('${copy.to}/$name'),
      };
      for (final MapEntry(key: original, value: copied) in originals.entries) {
        if (!await hasSameContent(original, copied)) return false;
      }
      for (final original in originals.keys) {
        await original.delete();
      }
      for (final path in copy.removableFolders) {
        final finderFile = File('$path/$_finderFile');
        if (finderFile.existsSync()) await finderFile.delete();
        await Directory(path).delete();
      }
      return true;
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<List<StoredImage>?> images() async {
    final folder = _folder;
    if (folder == null) return null;
    try {
      return _imagesIn(Directory(folder));
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<Uint8List?> read(String name) async {
    final file = _fileNamed(name);
    if (file == null) return null;
    try {
      return await file.readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<Uri?> locate(String name) async {
    final file = _fileNamed(name);
    return file == null || !file.existsSync() ? null : file.absolute.uri;
  }

  @override
  Future<String?> add(String path) async {
    final folder = _folder;
    if (folder == null || !_isImage(nameOf(path))) return null;
    File? incomplete;
    try {
      final copy = await copyWithoutReplacing(
        File(path),
        folder,
        onCreated: (created) => incomplete = created,
      );
      return copy.name;
    } on FileSystemException {
      final created = incomplete;
      if (created != null) await _discard([created.path], const []);
      return null;
    }
  }

  @override
  Future<bool> save(String name, Uint8List bytes) =>
      saveParts(name, Stream.value(bytes));

  @override
  Future<bool> saveParts(String name, Stream<Uint8List> parts) async {
    final file = isServiceFileName(name) ? _fileNamed(name) : null;
    if (file == null) return false;
    try {
      await file.create(exclusive: true);
    } on FileSystemException {
      return false;
    }
    try {
      final writer = file.openWrite();
      try {
        await writer.addStream(parts);
        await writer.flush();
      } finally {
        await writer.close();
      }
      return true;
    } on Object {
      await _discard([file.path], const []);
      return false;
    }
  }

  @override
  Future<bool> delete(String name) async {
    final file = _fileNamed(name);
    if (file == null) return false;
    try {
      await file.delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }

  Future<String> _realPathOf(Directory folder) async {
    try {
      return await folder.resolveSymbolicLinks();
    } on FileSystemException {
      return folder.path;
    }
  }

  File? _fileNamed(String name) {
    final folder = _folder;
    final isInside =
        nameOf(name) == name && (_isImage(name) || isServiceFileName(name));
    return folder == null || !isInside ? null : File('$folder/$name');
  }

  Future<void> _createFolders(
    AssetLocation location, {
    void Function(String path)? onCreated,
  }) async {
    final folder = Directory(location.folder);
    for (final directory in [folder.parent, folder]) {
      if (directory.existsSync()) continue;
      await directory.create();
      onCreated?.call(directory.path);
    }
  }

  Future<void> _discard(List<String> files, List<String> folders) async {
    for (final entry in [
      ...files.map(File.new),
      ...folders.reversed.map(Directory.new),
    ]) {
      try {
        await entry.delete();
      } on FileSystemException {
        continue;
      }
    }
  }

  List<File> _filesIn(List<FileSystemEntity> entries) => [
    for (final entry in entries)
      if (entry is File && nameOf(entry.path) != _finderFile) entry,
  ];

  List<StoredImage> _imagesIn(Directory folder) =>
      [
        for (final entry in folder.listSync())
          if (entry is File && _isImage(nameOf(entry.path)))
            StoredImage(name: nameOf(entry.path), path: entry.path),
      ]..sort(
        (one, other) =>
            one.name.toLowerCase().compareTo(other.name.toLowerCase()),
      );

  bool _isImage(String name) =>
      !name.startsWith('.') &&
      !isServiceFileName(name) &&
      _extensions.any(name.toLowerCase().endsWith);

  AssetFolderStatus _unavailable(AssetLocation? location) =>
      AssetFolderStatus(path: location?.folder ?? '');
}
