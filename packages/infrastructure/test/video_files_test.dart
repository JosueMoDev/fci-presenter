import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:infrastructure/electron.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

class _Access implements LocationAccess {
  new(this.home);

  final String home;

  @override
  Future<AssetLocation?> choose() async => null;

  @override
  Future<AssetLocation?> open(AssetLocation? location) async =>
      location ?? AssetLocation(path: home);

  @override
  Future<bool> reveal(String path) async => true;
}

const _name = 'servicio-1a.mp4';

Stream<Uint8List> _parts() => Stream.fromIterable([
  Uint8List.fromList([1, 2]),
  Uint8List.fromList([3]),
]);

Stream<Uint8List> _interrupted() async* {
  yield Uint8List.fromList([1, 2]);
  throw const FileSystemException('gone');
}

void main() {
  group('034 CA-01 en la carpeta de la Mac', () {
    late Directory root;
    late LocalAssetStore store;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('videos');
      store = LocalAssetStore(_Access(root.path));
    });
    tearDown(() => root.delete(recursive: true));

    test('se guarda por partes y se sabe dónde está', () async {
      expect(await store.saveParts(_name, _parts()), isFalse);
      expect(await store.locate(_name), isNull);
      await store.open(null);
      expect(await store.locate(_name), isNull);
      expect(await store.saveParts(_name, _parts()), isTrue);
      final located = await store.locate(_name);
      expect(File.fromUri(located ?? Uri()).readAsBytesSync(), [1, 2, 3]);
      expect(await store.saveParts(_name, _parts()), isFalse);
      expect(await store.read(_name), [1, 2, 3]);
      expect(await store.images(), isEmpty);
      expect(await store.locate('../$_name'), isNull);
    });

    test('una copia interrumpida no deja restos', () async {
      await store.open(null);
      expect(await store.saveParts(_name, _interrupted()), isFalse);
      expect(await store.locate(_name), isNull);
    });
  });

  group('034 CA-13 en Electron', () {
    late List<List<Object?>> requests;
    late bool succeeds;
    late ElectronAssetStore store;

    Future<Object?> request(String name, [Object? argument]) async {
      requests.add([name, argument]);
      return succeeds;
    }

    setUp(() {
      requests = [];
      succeeds = true;
      store = ElectronAssetStore(
        request: request,
        access: _Access('/casa'),
        readImage: (_) async => null,
        copyProgress: const Stream.empty(),
      );
    });

    test('se guarda por partes y tiene su dirección', () async {
      expect(await store.saveParts(_name, _parts()), isTrue);
      expect(requests, [
        [
          'images.append',
          {
            'name': _name,
            'data': base64Encode([1, 2]),
            'isFirst': true,
          },
        ],
        [
          'images.append',
          {
            'name': _name,
            'data': base64Encode([3]),
            'isFirst': false,
          },
        ],
      ]);
      expect((await store.locate(_name))?.path, '/__images/$_name');
    });

    test('una copia interrumpida no deja restos', () async {
      expect(await store.saveParts(_name, _interrupted()), isFalse);
      expect(requests.last, ['images.delete', _name]);
    });

    test('CA-09 pide convertir, y cancelar', () async {
      final converter = ElectronVideoConverter(request);
      expect(await converter.canConvert(_name), isTrue);
      expect(await converter.convert(_name, into: 'servicio-2.mov'), isTrue);
      await converter.cancel();
      expect(requests, [
        ['videos.canConvert', _name],
        [
          'videos.convert',
          {'name': _name, 'into': 'servicio-2.mov'},
        ],
        ['videos.cancel', null],
      ]);
      succeeds = false;
      expect(await converter.canConvert(_name), isFalse);
      expect(await converter.convert(_name, into: 'servicio-2.mov'), isFalse);
    });
  });
}
