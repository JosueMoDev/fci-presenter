import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:presenter/output/picture_codec.dart';

typedef ReadPicture = Future<Uint8List?> Function(String file);

class PictureLoader {
  new({
    required this._read,
    required this._reader,
    this._codec = const PictureCodec(),
  });

  static const int _maxOpenDocuments = 3;

  final ReadPicture _read;
  final PdfReader _reader;
  final PictureCodec _codec;
  final _documents = <String, PdfPages>{};
  Future<void> _last = Future.value();

  Future<ui.Image?> load(Picture picture, ui.Size within) =>
      _inOrder(() => _load(picture, within));

  Future<void> dispose() => _inOrder(() async {
    for (final document in _documents.values) {
      await document.close();
    }
    _documents.clear();
  });

  Future<T> _inOrder<T>(Future<T> Function() action) {
    final result = _last.then((_) => action());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<ui.Image?> _load(Picture picture, ui.Size within) async {
    final page = picture.page;
    if (page != null) return await _draw(picture.file, page, within);
    final bytes = await _read(picture.file);
    return bytes == null ? null : await _codec.decode(bytes, within);
  }

  Future<ui.Image?> _draw(String file, int page, ui.Size within) async {
    final document = await _documentNamed(file);
    final pixels = await document?.draw(
      page,
      maxWidth: within.width.round(),
      maxHeight: within.height.round(),
    );
    return pixels == null ? null : await _codec.fromPixels(pixels);
  }

  Future<PdfPages?> _documentNamed(String file) async {
    final open = _documents.remove(file);
    if (open != null) return _documents[file] = open;
    final bytes = await _read(file);
    if (bytes == null) return null;
    switch (await _reader.open(bytes)) {
      case Failure():
        return null;
      case Success(:final value):
        _documents[file] = value;
        if (_documents.length > _maxOpenDocuments) {
          await _documents.remove(_documents.keys.first)?.close();
        }
        return value;
    }
  }
}
