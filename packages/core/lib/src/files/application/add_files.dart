import 'dart:typed_data';

import 'package:core/src/assets/ports/asset_store.dart';
import 'package:core/src/files/domain/added_files.dart';
import 'package:core/src/files/domain/file_failure.dart';
import 'package:core/src/files/domain/incoming_file.dart';
import 'package:core/src/files/domain/service_file.dart';
import 'package:core/src/files/domain/service_file_name.dart';
import 'package:core/src/files/domain/video_signature.dart';
import 'package:core/src/files/ports/pdf_reader.dart';
import 'package:core/src/files/ports/video_converter.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/shared/new_id.dart';
import 'package:core/src/shared/result.dart';

enum _FileType {
  pdf('pdf', [0x25, 0x50, 0x44, 0x46, 0x2D]),
  jpeg('jpg', [0xFF, 0xD8, 0xFF]),
  png('png', [0x89, 0x50, 0x4E, 0x47]);

  new(this.extension, this.signature);

  final String extension;
  final List<int> signature;

  static _FileType? of(Uint8List bytes) =>
      values.where((type) => type._starts(bytes)).firstOrNull;

  bool _starts(Uint8List bytes) =>
      bytes.length >= signature.length &&
      signature.indexed.every((it) => bytes[it.$1] == it.$2);
}

sealed class _Saved {
  const new(this.file);

  final String file;
}

class _SavedPdf extends _Saved {
  const new(super.file, this.pageCount);

  final int pageCount;
}

class _SavedImage extends _Saved {
  const new(super.file);
}

class _SavedVideo extends _Saved {
  const new(super.file);
}

class _SavedUnplayable extends _Saved {
  const new(super.file, {required this.canConvert});

  final bool canConvert;
}

typedef CanOpenVideo = Future<bool> Function(String file);

class AddFiles {
  const new({
    required this._store,
    required this._reader,
    required this._canOpenImage,
    this._canOpenVideo,
    this._converter,
  });

  static final _digits = RegExp(r'\d+');
  static const _digitWidth = 12;

  final AssetStore _store;
  final PdfReader _reader;
  final Future<bool> Function(Uint8List bytes) _canOpenImage;
  final CanOpenVideo? _canOpenVideo;
  final VideoConverter? _converter;

  Future<AddedFiles> call(List<IncomingFile> files) async {
    final contents = <ProjectableContent>[];
    final images = <({String name, String file})>[];
    final rejected = <RejectedFile>[];
    final unplayable = <UnplayableVideo>[];
    for (final incoming in files) {
      switch (await _save(incoming)) {
        case Failure(:final reason):
          rejected.add(RejectedFile(name: incoming.name, reason: reason));
        case Success(value: _SavedPdf(:final file, :final pageCount)):
          contents.add(
            ServiceFile.pdf(
              id: newId(),
              name: incoming.name,
              file: file,
              pageCount: pageCount,
            ),
          );
        case Success(value: _SavedImage(:final file)):
          images.add((name: incoming.name, file: file));
        case Success(value: _SavedVideo(:final file)):
          contents.add(
            ServiceFile.video(id: newId(), name: incoming.name, file: file),
          );
        case Success(value: _SavedUnplayable(:final file, :final canConvert)):
          unplayable.add(
            UnplayableVideo(
              name: incoming.name,
              file: file,
              canConvert: canConvert,
            ),
          );
      }
    }
    if (images.isNotEmpty) {
      images.sort(
        (one, other) => _orderOf(one.name).compareTo(_orderOf(other.name)),
      );
      contents.add(ServiceFile.images(id: newId(), images: images));
    }
    return AddedFiles(
      contents: contents,
      rejected: rejected,
      unplayable: unplayable,
    );
  }

  Future<Result<_Saved, FileFailure>> _save(IncomingFile incoming) async {
    try {
      final head = await _headOf(incoming);
      final videoExtension = videoExtensionOf(head);
      if (videoExtension != null) {
        return await _saveVideo(incoming, videoExtension);
      }
      final type = _FileType.of(head);
      if (type == null) return const Failure(FileFailure.unsupported);
      return await _saveDocument(await incoming.read(), type);
    } on Object {
      return const Failure(FileFailure.unreadable);
    }
  }

  Future<Uint8List> _headOf(IncomingFile incoming) async {
    await for (final part in incoming.parts()) {
      return part;
    }
    return Uint8List(0);
  }

  Future<Result<_Saved, FileFailure>> _saveDocument(
    Uint8List bytes,
    _FileType type,
  ) async {
    final pages = type == _FileType.pdf
        ? await _countPages(bytes)
        : await _canOpenImage(bytes)
        ? const Success<int, FileFailure>(1)
        : const Failure<int, FileFailure>(FileFailure.damaged);
    switch (pages) {
      case Failure(:final reason):
        return Failure(reason);
      case Success(value: final pageCount):
        final file = newServiceFileName(type.extension);
        if (!await _saves(file, bytes)) {
          return const Failure(FileFailure.notSaved);
        }
        return Success(
          type == _FileType.pdf
              ? _SavedPdf(file, pageCount)
              : _SavedImage(file),
        );
    }
  }

  Future<Result<_Saved, FileFailure>> _saveVideo(
    IncomingFile incoming,
    String extension,
  ) async {
    final file = newServiceFileName(extension);
    if (!await _savesParts(file, incoming)) {
      return const Failure(FileFailure.notSaved);
    }
    return Success(
      await _canPlay(file)
          ? _SavedVideo(file)
          : _SavedUnplayable(file, canConvert: await _canConvert(file)),
    );
  }

  Future<bool> _savesParts(String file, IncomingFile incoming) async {
    try {
      return await _store.saveParts(file, incoming.parts());
    } on Object {
      return false;
    }
  }

  Future<bool> _canPlay(String file) async {
    try {
      return await _canOpenVideo?.call(file) ?? false;
    } on Object {
      return false;
    }
  }

  Future<bool> _canConvert(String file) async {
    try {
      return await _converter?.canConvert(file) ?? false;
    } on Object {
      return false;
    }
  }

  Future<bool> _saves(String file, Uint8List bytes) async {
    try {
      return await _store.save(file, bytes);
    } on Object {
      return false;
    }
  }

  Future<Result<int, FileFailure>> _countPages(Uint8List bytes) async {
    switch (await _reader.open(bytes)) {
      case Failure(:final reason):
        return Failure(reason);
      case Success(value: final pdf):
        final count = pdf.count;
        await pdf.close();
        return count > 0 ? Success(count) : const Failure(FileFailure.damaged);
    }
  }

  String _orderOf(String name) => name.toLowerCase().replaceAllMapped(
    _digits,
    (match) => (match[0] ?? '').padLeft(_digitWidth, '0'),
  );
}
