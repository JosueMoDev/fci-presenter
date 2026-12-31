import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class _Store extends Mock implements AssetStore;

class _Pdf implements PdfPages {
  new(this.count);

  @override
  final int count;
  bool isClosed = false;

  @override
  Future<PagePixels?> draw(
    int page, {
    required int maxWidth,
    required int maxHeight,
  }) async => null;

  @override
  Future<void> close() async => isClosed = true;
}

class _Reader implements PdfReader {
  Result<PdfPages, FileFailure> answer = Success(_Pdf(12));

  @override
  Future<Result<PdfPages, FileFailure>> open(Uint8List bytes) async => answer;
}

IncomingFile _file(String name, List<int> bytes) =>
    IncomingFile(name: name, read: () async => Uint8List.fromList(bytes));

IncomingFile _pdf(String name) => _file(name, '%PDF-1.7'.codeUnits);

IncomingFile _jpg(String name) => _file(name, [0xFF, 0xD8, 0xFF, 0xE0]);

IncomingFile _png(String name) => _file(name, [0x89, 0x50, 0x4E, 0x47]);

void main() {
  late _Store store;
  late _Reader reader;
  late bool canOpenImages;
  late AddFiles addFiles;

  setUpAll(() => registerFallbackValue(Uint8List(0)));

  setUp(() {
    store = _Store();
    reader = _Reader();
    canOpenImages = true;
    when(() => store.save(any(), any())).thenAnswer((_) async => true);
    when(() => store.delete(any())).thenAnswer((_) async => true);
    addFiles = AddFiles(
      store: store,
      reader: reader,
      canOpenImage: (_) async => canOpenImages,
    );
  });

  test('033 CA-01 un PDF se agrega con todas sus páginas', () async {
    final added = await addFiles([_pdf('Informe.pdf')]);
    final content = added.contents.single;
    expect(added.rejected, isEmpty);
    expect(content.origin.module, ServiceFile.module);
    expect(content.title, 'Informe.pdf');
    expect(content.fragments, hasLength(12));
    expect(content.fragments.last.text, 'Página 12');
    expect(content.fragments.last.picture?.page, 12);
    expect(ServiceFile.isPdf(content), isTrue);
    final file = content.fragments.first.picture?.file ?? '';
    expect(isServiceFileName(file), isTrue);
    expect(file, endsWith('.pdf'));
    verify(() => store.save(file, any())).called(1);
  });

  test('033 CA-01 una imagen es un archivo de una sola página', () async {
    final content = (await addFiles([_jpg('Foto.JPG')])).contents.single;
    expect(content.title, 'Foto.JPG');
    expect(content.fragments.single.picture?.page, isNull);
    expect(content.fragments.single.picture?.file, endsWith('.jpg'));
    expect(ServiceFile.isPdf(content), isFalse);
  });

  test(
    '033 CA-01 varias imágenes forman un grupo ordenado por nombre',
    () async {
      final added = await addFiles([
        _png('foto 10.png'),
        _jpg('Foto 2.jpg'),
        _pdf('Informe.pdf'),
        _jpg('foto 1.jpg'),
      ]);
      expect(added.contents, hasLength(2));
      final group = added.contents.firstWhere((it) => !ServiceFile.isPdf(it));
      expect(group.fragments.map((image) => image.text), [
        'foto 1.jpg',
        'Foto 2.jpg',
        'foto 10.png',
      ]);
      expect(group.title, 'foto 1.jpg y 2 más');
    },
  );

  test('033 CA-07 dice por qué no se agrega cada archivo', () async {
    canOpenImages = false;
    final added = await addFiles([
      _jpg('rota.jpg'),
      _file('nota.pdf', 'hola'.codeUnits),
      IncomingFile(name: 'carpeta', read: () => throw Exception('folder')),
    ]);
    expect(added.contents, isEmpty);
    expect(added.rejected, const [
      RejectedFile(name: 'rota.jpg', reason: FileFailure.damaged),
      RejectedFile(name: 'nota.pdf', reason: FileFailure.unsupported),
      RejectedFile(name: 'carpeta', reason: FileFailure.unreadable),
    ]);
    verifyNever(() => store.save(any(), any()));
  });

  test('033 CA-07 un PDF con contraseña o sin páginas no se agrega', () async {
    reader.answer = const Failure(FileFailure.needsPassword);
    final locked = await addFiles([_pdf('clave.pdf')]);
    expect(locked.rejected.single.reason, FileFailure.needsPassword);
    final empty = _Pdf(0);
    reader.answer = Success(empty);
    final added = await addFiles([_pdf('vacio.pdf')]);
    expect(added.rejected.single.reason, FileFailure.damaged);
    expect(empty.isClosed, isTrue);
  });

  test('033 CA-07 si no se puede guardar, no se agrega', () async {
    when(() => store.save(any(), any())).thenAnswer((_) async => false);
    final added = await addFiles([_pdf('a.pdf'), _jpg('b.jpg')]);
    expect(added.contents, isEmpty);
    expect(added.rejected.map((file) => file.reason), [
      FileFailure.notSaved,
      FileFailure.notSaved,
    ]);
  });

  test('033 se ordenan y se quitan las imágenes de un grupo', () async {
    final group = (await addFiles([
      _jpg('a.jpg'),
      _jpg('b.jpg'),
      _jpg('c.jpg'),
    ])).contents.single;
    final moved = ServiceFile.moveImage(group, 0, 1);
    expect(moved.fragments.map((image) => image.text), [
      'b.jpg',
      'a.jpg',
      'c.jpg',
    ]);
    expect(moved.title, 'b.jpg y 2 más');
    expect(moved.origin, group.origin);
    expect(ServiceFile.moveImage(group, 0, -1), group);
    expect(ServiceFile.moveImage(group, 2, 3), group);
    final less = ServiceFile.withoutImage(moved, 0);
    expect(less.title, 'a.jpg y 1 más');
    final one = ServiceFile.withoutImage(less, 1);
    expect(one.title, 'a.jpg');
    expect(ServiceFile.withoutImage(one, 0), one);
  });

  test('033 los archivos van al final de Mi servicio', () async {
    final file = (await addFiles([_pdf('a.pdf')])).contents.single;
    final plan = const ServicePlan().add(file);
    expect(plan.itemsIn(ServiceSection.files).single.content, file);
    expect(ServiceStep.values.last, ServiceStep.files);
    expect(const ServicePlan().isReady(ServiceStep.files), isFalse);
    expect(plan.isReady(ServiceStep.files), isTrue);
    expect(ServiceFile.namesIn([file]), {file.fragments.first.picture?.file});
  });

  test('033 CA-09 lo que está en vivo se recupera con su página', () async {
    final file = (await addFiles([_pdf('a.pdf')])).contents.single;
    final live = applyCommand(
      const ProjectionState(),
      Project(content: file, fragmentId: file.fragments[4].id),
    );
    expect(ProjectionState.fromJson(live.toJson()), live);
  });
}
