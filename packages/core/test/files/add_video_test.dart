import 'dart:async';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _Store extends Mock implements AssetStore;

class _Reader extends Mock implements PdfReader;

class _Converter implements VideoConverter {
  bool canDo = true;
  bool succeeds = true;
  final List<(String, String)> converted = [];

  @override
  Future<bool> canConvert(String file) async => canDo;

  @override
  Future<bool> convert(String file, {required String into}) async {
    converted.add((file, into));
    return succeeds;
  }

  @override
  Future<void> cancel() async => succeeds = false;
}

Uint8List _movie(String brand) =>
    Uint8List.fromList([0, 0, 0, 20, ...'ftyp$brand'.codeUnits]);

IncomingFile _file(String name, Uint8List bytes) => IncomingFile(
  name: name,
  read: () => throw StateError('A video is never read whole'),
  readParts: () => Stream.fromIterable([bytes, Uint8List(5)]),
);

void main() {
  late _Store store;
  late _Converter converter;
  late bool canOpenVideos;
  late Map<String, List<int>> saved;
  late AddFiles addFiles;

  setUpAll(() => registerFallbackValue(const Stream<Uint8List>.empty()));

  setUp(() {
    store = _Store();
    converter = _Converter();
    canOpenVideos = true;
    saved = {};
    when(() => store.saveParts(any(), any())).thenAnswer((call) async {
      final parts = call.positionalArguments.last as Stream<Uint8List>;
      saved['${call.positionalArguments.first}'] = [
        await for (final part in parts) ...part,
      ];
      return true;
    });
    when(() => store.delete(any())).thenAnswer((call) async {
      return saved.remove(call.positionalArguments.first) != null;
    });
    addFiles = AddFiles(
      store: store,
      reader: _Reader(),
      canOpenImage: (_) async => true,
      canOpenVideo: (_) async => canOpenVideos,
      converter: converter,
    );
  });

  test('034 CA-01 cada video queda aparte, copiado por partes', () async {
    final added = await addFiles([
      _file('Boda.MOV', _movie('qt  ')),
      _file('clip.mp4', _movie('isom')),
    ]);
    expect(added.rejected, isEmpty);
    expect(added.unplayable, isEmpty);
    expect(added.contents.map((it) => it.title), ['Boda.MOV', 'clip.mp4']);
    expect(added.contents.every(ServiceFile.isVideo), isTrue);
    final names = added.contents
        .map((content) => content.fragments.single.video ?? '')
        .toList();
    expect(names.first, endsWith('.mov'));
    expect(names.last, endsWith('.mp4'));
    expect(names.every(isServiceFileName), isTrue);
    expect(ServiceFile.namesIn(added.contents), names.toSet());
    expect(saved[names.first], hasLength(17));
  });

  test('034 CA-10 el tipo se reconoce por el contenido', () async {
    final added = await addFiles([
      _file('falso.mp4', Uint8List.fromList('#!/bin/sh rm'.codeUnits)),
      _file('foto.mov', _movie('heic')),
      _file('corto.mp4', Uint8List.fromList([0, 0])),
      _file('vacio.mp4', Uint8List(0)),
    ]);
    expect(added.contents, isEmpty);
    expect(added.unplayable, isEmpty);
    expect(added.rejected.map((it) => it.reason).toSet(), {
      FileFailure.unsupported,
    });
    expect(saved, isEmpty);
  });

  test('034 CA-01 dice cuando no se pudo leer o guardar', () async {
    when(() => store.saveParts(any(), any())).thenAnswer((_) async => false);
    final added = await addFiles([
      _file('clip.mp4', _movie('isom')),
      IncomingFile(
        name: 'usb.mp4',
        read: () => throw StateError('A video is never read whole'),
        readParts: () => Stream.error(Exception('gone')),
      ),
    ]);
    expect(added.rejected, const [
      RejectedFile(name: 'clip.mp4', reason: FileFailure.notSaved),
      RejectedFile(name: 'usb.mp4', reason: FileFailure.unreadable),
    ]);
  });

  test('034 CA-08 un video que no se abre no se agrega', () async {
    canOpenVideos = false;
    final added = await addFiles([_file('clip.mov', _movie('qt  '))]);
    expect(added.contents, isEmpty);
    expect(added.rejected, isEmpty);
    expect(added.unplayable.single.name, 'clip.mov');
    expect(added.unplayable.single.canConvert, isTrue);
    expect(saved.keys, [added.unplayable.single.file]);
  });

  test('034 CA-08 no ofrece convertir lo que no se puede convertir', () async {
    canOpenVideos = false;
    converter.canDo = false;
    final added = await addFiles([_file('clip.mov', _movie('qt  '))]);
    expect(added.unplayable.single.canConvert, isFalse);
  });

  group('034 CA-09', () {
    const video = UnplayableVideo(
      name: 'clip.mov',
      file: 'servicio-1.mov',
      canConvert: true,
    );

    Future<ProjectableContent?> convert() => ConvertVideo(
      store: store,
      converter: converter,
      canOpenVideo: (_) async => canOpenVideos,
    )(video);

    setUp(() => saved['servicio-1.mov'] = [1]);

    test('agrega el resultado y borra la copia que no se abría', () async {
      final content = await convert();
      expect(content?.title, 'clip.mov');
      expect(content?.fragments.single.video, converter.converted.single.$2);
      expect(converter.converted.single.$1, 'servicio-1.mov');
      expect(isServiceFileName(converter.converted.single.$2), isTrue);
      expect(saved, isEmpty);
    });

    test('si falla o se cancela, no agrega nada', () async {
      converter.succeeds = false;
      expect(await convert(), isNull);
      expect(saved, isEmpty);
    });

    test('comprueba el resultado antes de agregarlo', () async {
      canOpenVideos = false;
      expect(await convert(), isNull);
      verify(() => store.delete(converter.converted.single.$2)).called(1);
    });
  });

  test('034 CA-01 el video se guarda y se recupera como fragmento', () {
    final video = ServiceFile.video(
      id: 'v',
      name: 'clip.mp4',
      file: 'servicio-1.mp4',
    );
    final fragment = video.fragments.single;
    expect(fragmentFromJson(fragmentToJson(fragment)), fragment);
    expect(ServiceFile.isPdf(video), isFalse);
  });
}
