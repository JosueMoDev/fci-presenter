import 'dart:math';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfrxReader implements PdfReader {
  const new();

  @override
  Future<Result<PdfPages, FileFailure>> open(Uint8List bytes) async {
    try {
      await pdfrxFlutterInitialize();
      return Success(_PdfrxPages(await PdfDocument.openData(bytes)));
    } on PdfPasswordException {
      return const Failure(FileFailure.needsPassword);
    } on Object {
      return const Failure(FileFailure.damaged);
    }
  }
}

class _PdfrxPages implements PdfPages {
  const new(this._document);

  static const _white = 0xFFFFFFFF;

  final PdfDocument _document;

  @override
  int get count => _document.pages.length;

  @override
  Future<PagePixels?> draw(
    int page, {
    required int maxWidth,
    required int maxHeight,
  }) async {
    final source = _document.pages[page - 1];
    final scale = min(maxWidth / source.width, maxHeight / source.height);
    final image = await source.render(
      fullWidth: (source.width * scale).roundToDouble(),
      fullHeight: (source.height * scale).roundToDouble(),
      backgroundColor: _white,
    );
    if (image == null) return null;
    final pixels = (
      width: image.width,
      height: image.height,
      bgra: Uint8List.fromList(image.pixels),
    );
    image.dispose();
    return pixels;
  }

  @override
  Future<void> close() => _document.dispose();
}
