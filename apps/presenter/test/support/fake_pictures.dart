import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/picture_codec.dart';

import 'fake_assets.dart';

const _lockedPdf = 'clave';

XFile pdfFile(String name, {int pages = 3}) =>
    pickedFile(name, bytes: '%PDF-$pages'.codeUnits);

XFile lockedPdfFile(String name) =>
    pickedFile(name, bytes: '%PDF-$_lockedPdf'.codeUnits);

XFile photoFile(String name) => pickedFile(name, bytes: [0xFF, 0xD8, 0xFF, 0]);

XFile brokenPhotoFile(String name) =>
    pickedFile(name, bytes: [0xFF, 0xD8, 0xFF, 1]);

ProjectableContent storedPdf(FakeAssets assets, {int pages = 3}) {
  const file = 'servicio-informe.pdf';
  assets.saved[file] = Uint8List.fromList('%PDF-$pages'.codeUnits);
  return ServiceFile.pdf(
    id: 'informe',
    name: 'Informe.pdf',
    file: file,
    pageCount: pages,
  );
}

class FakeCodec extends PictureCodec {
  static const photoWidth = 7;
  static const _maxPages = 6;
  static final _images = <int, ui.Image>{};

  Completer<void>? gate;

  static Future<void> prepare() async {
    for (final width in [
      photoWidth,
      for (var page = 1; page <= _maxPages; page++) page,
    ]) {
      _images[width] ??= await createTestImage(width: width);
    }
  }

  @override
  Future<ui.Image?> decode(Uint8List bytes, ui.Size within) async {
    await gate?.future;
    return bytes.last == 1 ? null : _images[photoWidth]?.clone();
  }

  @override
  Future<ui.Image> fromPixels(PagePixels page) async {
    await gate?.future;
    final image = _images[page.width];
    if (image == null) throw StateError('Prepare the images first');
    return image.clone();
  }
}

class FakePdfReader implements PdfReader {
  const new();

  @override
  Future<Result<PdfPages, FileFailure>> open(Uint8List bytes) async {
    final content = String.fromCharCodes(bytes).split('-').last;
    if (content == _lockedPdf) return const Failure(FileFailure.needsPassword);
    final count = int.tryParse(content);
    return count == null
        ? const Failure(FileFailure.damaged)
        : Success(_FakePages(count));
  }
}

class _FakePages implements PdfPages {
  const new(this.count);

  @override
  final int count;

  @override
  Future<PagePixels?> draw(
    int page, {
    required int maxWidth,
    required int maxHeight,
  }) async => (width: page, height: 1, bgra: Uint8List(0));

  @override
  Future<void> close() async {}
}
