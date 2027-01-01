import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

class _Access implements LocationAccess {
  new(this.home);

  final String home;
  final denied = <String>{};

  @override
  Future<AssetLocation?> choose() async => null;

  @override
  Future<AssetLocation?> open(AssetLocation? location) async {
    final opened = location ?? AssetLocation(path: home);
    return denied.contains(opened.path) ? null : opened;
  }

  @override
  Future<bool> reveal(String path) async => true;
}

AssetCopy get _missing => throw StateError('Nothing was copied');

void main() {
  late Directory root;
  late _Access access;
  late LocalAssetStore store;
  late AssetLocation usb;
  late String oldFolder;
  late String newFolder;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('assets');
    final home = await Directory('${root.path}/home').create();
    usb = AssetLocation(path: '${root.path}/usb');
    await Directory(usb.path).create();
    access = _Access(home.path);
    store = LocalAssetStore(access);
    oldFolder = '${home.path}/fci/assets';
    newFolder = '${usb.path}/fci/assets';
  });
  tearDown(() async {
    await Process.run('chmod', ['-R', 'u+rwx', root.path]);
    await root.delete(recursive: true);
  });

  Future<void> write(String folder, Map<String, String> files) async {
    await Directory(folder).create(recursive: true);
    for (final MapEntry(key: name, value: content) in files.entries) {
      await File('$folder/$name').writeAsString(content);
    }
  }

  Map<String, String> contentsOf(String folder) => {
    for (final entry in Directory(folder).listSync(recursive: true))
      if (entry is File)
        entry.path.substring(folder.length + 1): entry.readAsStringSync(),
  };

  Future<AssetCopy?> copyToUsb([List<double>? progress]) => store.copy(
    from: null,
    to: usb,
    onProgress: (value) => progress?.add(value),
  );

  test('CA-01 opening creates the folder, inspecting does not', () async {
    expect((await store.inspect(null)).imageCount, 0);
    expect(Directory(oldFolder).existsSync(), isFalse);

    expect(
      await store.open(null),
      AssetFolderStatus(path: oldFolder, imageCount: 0),
    );
    expect(Directory(oldFolder).existsSync(), isTrue);
  });

  test('CA-02 CA-06 opening keeps the files and counts images', () async {
    const files = {'a.jpg': 'a', 'B.PNG': 'b', '.c.png': 'c', 'd.txt': 'd'};
    await write(oldFolder, files);

    final status = await store.open(null);
    expect(status.imageCount, 2);
    expect(status.fileCount, Directory(oldFolder).listSync().length);
    expect(contentsOf(oldFolder), files);
    expect((await store.images())?.map((image) => image.name), [
      'a.jpg',
      'B.PNG',
    ]);
  });

  test('CA-07 a location without access or missing is unavailable', () async {
    access.denied.add(usb.path);
    expect((await store.open(usb)).isAvailable, isFalse);
    expect(await store.images(), isNull);
    expect(await store.read('a.jpg'), isNull);
    expect(await store.add('${root.path}/a.jpg'), isNull);

    final missing = AssetLocation(path: '${root.path}/missing');
    expect((await store.open(missing)).isAvailable, isFalse);
    expect(Directory(missing.path).existsSync(), isFalse);
  });

  test('CA-08 copies everything before the originals are removed', () async {
    const files = {'a.jpg': 'a', 'b.png': 'b', 'notes.txt': 'n', '.x': 'x'};
    await write(oldFolder, files);
    await write(oldFolder, {'.DS_Store': 'finder'});
    await write(access.home, {'personal.jpg': 'mine'});
    final progress = <double>[];

    final copy = await copyToUsb(progress);

    expect(contentsOf(newFolder), files);
    expect(contentsOf(oldFolder), hasLength(5));
    expect(progress, [0.25, 0.5, 0.75, 1]);

    expect(await store.removeOriginals(copy ?? _missing), isTrue);
    expect(contentsOf(newFolder), files);
    expect(contentsOf(access.home), {'personal.jpg': 'mine'});
    expect(Directory('${access.home}/fci').existsSync(), isFalse);
  });

  test('CA-11 other things inside fci are kept', () async {
    await write(oldFolder, {'a.jpg': 'a'});
    await write('${access.home}/fci', {'other.txt': 'mine'});

    final copy = await copyToUsb();
    await store.removeOriginals(copy ?? _missing);

    expect(contentsOf(access.home), {'fci/other.txt': 'mine'});
    expect(Directory(oldFolder).existsSync(), isFalse);
  });

  test('CA-11 the chosen location itself is never removed', () async {
    final chosen = AssetLocation(path: '${root.path}/fci');
    await write(chosen.folder, {'a.jpg': 'a'});

    final copy = await store.copy(from: chosen, to: usb, onProgress: (_) {});
    await store.removeOriginals(copy ?? _missing);

    expect(Directory(chosen.path).existsSync(), isTrue);
    expect(Directory(chosen.folder).existsSync(), isFalse);
  });

  test('CA-10 the files of the new folder are never replaced', () async {
    await write(oldFolder, {'a.jpg': 'old', 'same.jpg': 's'});
    await write(newFolder, {'a.jpg': 'new', 'same.jpg': 's'});

    final copy = await copyToUsb();

    expect(copy?.newNames, {'a.jpg': 'a (2).jpg', 'same.jpg': 'same.jpg'});
    expect(contentsOf(newFolder), {
      'a.jpg': 'new',
      'a (2).jpg': 'old',
      'same.jpg': 's',
    });
    await store.undo(copy ?? _missing);
    expect(contentsOf(newFolder), {'a.jpg': 'new', 'same.jpg': 's'});
    expect(contentsOf(oldFolder), {'a.jpg': 'old', 'same.jpg': 's'});
  });

  test('CA-09 a file that cannot be copied leaves all as it was', () async {
    const files = {'a.jpg': 'a', 'b.jpg': 'b', 'c.jpg': 'c'};
    await write(oldFolder, files);
    await Process.run('chmod', ['000', '$oldFolder/c.jpg']);

    expect(await copyToUsb(), isNull);

    await Process.run('chmod', ['644', '$oldFolder/c.jpg']);
    expect(contentsOf(oldFolder), files);
    expect(Directory('${usb.path}/fci').existsSync(), isFalse);
  });

  test('CA-09 a location that cannot be written leaves all', () async {
    await write(oldFolder, {'a.jpg': 'a'});
    await Process.run('chmod', ['555', usb.path]);

    expect(await copyToUsb(), isNull);
    expect(contentsOf(oldFolder), {'a.jpg': 'a'});
  });

  test('CA-09 an original changed after the copy is not removed', () async {
    await write(oldFolder, {'a.jpg': 'a', 'b.jpg': 'b'});
    final copy = await copyToUsb();
    await write(oldFolder, {'b.jpg': 'edited'});

    expect(await store.removeOriginals(copy ?? _missing), isFalse);
    expect(contentsOf(oldFolder), {'a.jpg': 'a', 'b.jpg': 'edited'});
  });

  test('CA-09 a copy that disappeared keeps the originals', () async {
    await write(oldFolder, {'a.jpg': 'a'});
    final copy = await copyToUsb();
    await Directory(newFolder).delete(recursive: true);

    expect(await store.removeOriginals(copy ?? _missing), isFalse);
    expect(contentsOf(oldFolder), {'a.jpg': 'a'});
  });

  test('CA-08 with subfolders the previous folder is kept', () async {
    await write(oldFolder, {'a.jpg': 'a'});
    await write('$oldFolder/navidad', {'b.jpg': 'b'});

    final copy = await copyToUsb();

    expect(copy?.hasSubfolders, isTrue);
    expect(await store.removeOriginals(copy ?? _missing), isFalse);
    expect(contentsOf(oldFolder), {'a.jpg': 'a', 'navidad/b.jpg': 'b'});
  });

  test('CA-08 the same folder by another path loses nothing', () async {
    await write(oldFolder, {'a.jpg': 'a'});
    final link = await Link('${root.path}/link').create(access.home);

    final copy = await store.copy(
      from: null,
      to: AssetLocation(path: link.path),
      onProgress: (_) {},
    );
    await store.removeOriginals(copy ?? _missing);

    expect(contentsOf(oldFolder), {'a.jpg': 'a'});
  });

  test('CA-08 a previous folder deleted by hand does not stop it', () async {
    final copy = await copyToUsb();

    expect(copy?.newNames, isEmpty);
    expect(await store.removeOriginals(copy ?? _missing), isTrue);
    expect(contentsOf(newFolder), isEmpty);
  });

  test('CA-09 a folder cannot move inside itself', () async {
    await write(oldFolder, {'a.jpg': 'a'});

    final copy = await store.copy(
      from: null,
      to: AssetLocation(path: oldFolder.replaceFirst('/assets', '/assets/x')),
      onProgress: (_) {},
    );

    expect(copy, isNull);
    expect(contentsOf(oldFolder), {'a.jpg': 'a'});
  });

  test('007 CA-03 adding copies once and keeps the original', () async {
    await store.open(null);
    await write('${root.path}/one', {'a.jpg': '1'});
    await write('${root.path}/two', {'a.jpg': '2'});

    expect(await store.add('${root.path}/one/a.jpg'), 'a.jpg');
    expect(await store.add('${root.path}/one/a.jpg'), 'a.jpg');
    expect(await store.add('${root.path}/two/a.jpg'), 'a (2).jpg');

    expect(contentsOf(oldFolder), {'a.jpg': '1', 'a (2).jpg': '2'});
    expect(contentsOf('${root.path}/one'), {'a.jpg': '1'});
    expect(await store.read('a (2).jpg'), '2'.codeUnits);
  });

  test('007 CA-10 only JPG and PNG are added', () async {
    await store.open(null);
    await write(root.path, {'a.pdf': 'a'});

    expect(await store.add('${root.path}/a.pdf'), isNull);
    expect(await store.add('${root.path}/missing.jpg'), isNull);
    expect(contentsOf(oldFolder), isEmpty);
  });

  test('007 CA-12 deleting never leaves the folder', () async {
    await write(oldFolder, {'a.jpg': 'a'});
    await write(access.home, {'b.jpg': 'mine'});
    await store.open(null);

    expect(await store.delete('../../b.jpg'), isFalse);
    expect(await store.delete('a.jpg'), isTrue);
    expect(await store.delete('a.jpg'), isFalse);
    expect(contentsOf(access.home), {'b.jpg': 'mine'});
  });

  group('033 los archivos del servicio', () {
    const name = 'servicio-12ab.pdf';
    final bytes = Uint8List.fromList([1, 2, 3]);

    test('CA-03 se guardan, se leen y se borran', () async {
      expect(await store.save(name, bytes), isFalse);
      await store.open(null);
      expect(await store.save(name, bytes), isTrue);
      expect(await store.read(name), bytes);
      expect(await store.save(name, bytes), isFalse);
      expect(await store.delete(name), isTrue);
      expect(await store.read(name), isNull);
    });

    test('no aparecen entre las imágenes de fondo', () async {
      await store.open(null);
      await store.save('servicio-1.jpg', bytes);
      expect(await store.images(), isEmpty);
      expect(await store.read('servicio-1.jpg'), bytes);
    });

    test('solo acepta nombres de la app', () async {
      await store.open(null);
      for (final other in ['../servicio-1.pdf', 'foto.jpg', 'x.pdf']) {
        expect(await store.save(other, bytes), isFalse, reason: other);
      }
      expect(contentsOf(oldFolder), isEmpty);
    });
  });
}
