import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/themes/image_decoder.dart';

import 'fake_pictures.dart';
import 'fake_videos.dart';

class FakeAssets implements AssetStore {
  static const defaultFolder = '/Users/iglesia/dev/fci/assets';

  static late ui.Image picture;

  static Future<void> prepare() async {
    picture = await createTestImage(width: 4, height: 4);
    await FakeCodec.prepare();
  }

  final folders = <String, Set<String>>{
    defaultFolder: {'cielo.jpg', 'mar.png'},
  };
  final unavailable = <String>{};
  final damaged = <String>{};
  final calls = <String>[];
  final saved = <String, Uint8List>{};
  final codec = FakeCodec();
  final videos = FakeVideos();
  bool failsToSave = false;
  AssetLocation? nextLocation;
  List<XFile> nextFiles = [];
  Completer<void>? copyGate;
  Completer<void>? readGate;
  bool failsToCopy = false;
  bool hasSubfolders = false;
  Map<String, String> renames = {};
  String? _open;

  Set<String> get current => folders[_open] ?? {};

  List<Override> get overrides => [
    assetStoreProvider.overrideWithValue(this),
    locationAccessProvider.overrideWithValue(_FakeAccess(this)),
    pickImagesProvider.overrideWithValue(() async => nextFiles),
    pickFilesProvider.overrideWithValue(() async => nextFiles),
    pdfReaderProvider.overrideWithValue(const FakePdfReader()),
    pictureCodecProvider.overrideWithValue(codec),
    ...videos.overrides,
    decodeImageProvider.overrideWithValue(
      (bytes) async => damaged.contains(String.fromCharCodes(bytes))
          ? null
          : picture.clone(),
    ),
  ];

  String _folderOf(AssetLocation? location) =>
      location?.folder ?? defaultFolder;

  @override
  Future<AssetFolderStatus> inspect(AssetLocation? location) async {
    final folder = _folderOf(location);
    return AssetFolderStatus(
      path: folder,
      imageCount: unavailable.contains(folder)
          ? null
          : folders[folder]?.length ?? 0,
      fileCount: folders[folder]?.length ?? 0,
    );
  }

  @override
  Future<AssetFolderStatus> open(AssetLocation? location) async {
    final folder = _folderOf(location);
    calls.add('open $folder');
    if (unavailable.contains(folder)) {
      _open = null;
    } else {
      folders.putIfAbsent(folder, () => {});
      _open = folder;
    }
    return await inspect(location);
  }

  @override
  Future<AssetCopy?> copy({
    required AssetLocation? from,
    required AssetLocation? to,
    required void Function(double progress) onProgress,
  }) async {
    calls.add('copy');
    onProgress(0.5);
    await copyGate?.future;
    if (failsToCopy) return null;
    final names = {
      for (final name in folders[_folderOf(from)] ?? const <String>{})
        name: renames[name] ?? name,
    };
    folders[_folderOf(to)] = names.values.toSet();
    return AssetCopy(
      from: _folderOf(from),
      to: _folderOf(to),
      newNames: names,
      created: const [],
      createdFolders: const [],
      removableFolders: const [],
      hasSubfolders: hasSubfolders,
    );
  }

  @override
  Future<void> undo(AssetCopy copy) async {
    calls.add('undo');
    folders.remove(copy.to);
  }

  @override
  Future<bool> removeOriginals(AssetCopy copy) async {
    calls.add('remove ${copy.from}');
    if (copy.hasSubfolders) return false;
    folders.remove(copy.from);
    return true;
  }

  @override
  Future<List<StoredImage>?> images() async => _open == null
      ? null
      : [
          for (final name in current)
            StoredImage(name: name, path: '/no/$name'),
        ];

  @override
  Future<Uint8List?> read(String name) async {
    calls.add('read $name');
    await readGate?.future;
    if (saved[name] case final bytes?) return bytes;
    return current.contains(name) ? Uint8List.fromList(name.codeUnits) : null;
  }

  @override
  Future<String?> add(String path) async {
    final name = path.split('/').last;
    if (!name.endsWith('.jpg') && !name.endsWith('.png')) return null;
    current.add(name);
    return name;
  }

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (failsToSave) return false;
    saved[name] = bytes;
    return true;
  }

  @override
  Future<Uri?> locate(String name) async =>
      saved.containsKey(name) || videos.converted.contains(name)
      ? Uri.file('/no/$name')
      : null;

  @override
  Future<bool> saveParts(String name, Stream<Uint8List> parts) async =>
      await save(
        name,
        Uint8List.fromList([await for (final part in parts) ...part]),
      );

  @override
  Future<bool> delete(String name) async =>
      saved.remove(name) != null || current.remove(name);
}

XFile pickedFile(String name, {List<int>? bytes}) =>
    _PickedFile('/Users/iglesia/Fotos/$name', name, bytes ?? name.codeUnits);

class _PickedFile extends XFile {
  new(super.path, this.name, this._bytes);

  final List<int> _bytes;

  @override
  final String name;

  @override
  Future<int> length() async => _bytes.length;

  @override
  Stream<Uint8List> openRead([int? start, int? end]) async* {
    yield Uint8List.fromList(_bytes.sublist(start ?? 0, end));
  }

  @override
  Future<Uint8List> readAsBytes() async => Uint8List.fromList(_bytes);
}

class _FakeAccess implements LocationAccess {
  new(this._assets);

  final FakeAssets _assets;

  @override
  Future<AssetLocation?> choose() async => _assets.nextLocation;

  @override
  Future<AssetLocation?> open(AssetLocation? location) async => location;

  @override
  Future<bool> reveal(String path) async {
    _assets.calls.add('reveal $path');
    return true;
  }
}
