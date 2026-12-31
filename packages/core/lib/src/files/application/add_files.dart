import 'dart:typed_data';

import 'package:core/src/assets/ports/asset_store.dart';
import 'package:core/src/files/domain/added_files.dart';
import 'package:core/src/files/domain/file_failure.dart';
import 'package:core/src/files/domain/incoming_file.dart';
import 'package:core/src/files/domain/service_file.dart';
import 'package:core/src/files/domain/service_file_name.dart';
import 'package:core/src/files/ports/pdf_reader.dart';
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

typedef _Saved = ({_FileType type, String file, int pageCount});

class AddFiles {
  const new({
    required this._store,
    required this._reader,
    required this._canOpenImage,
  });

  static final _digits = RegExp(r'\d+');
  static const _digitWidth = 12;

  final AssetStore _store;
  final PdfReader _reader;
  final Future<bool> Function(Uint8List bytes) _canOpenImage;

  Future<AddedFiles> call(List<IncomingFile> files) async {
    final contents = <ProjectableContent>[];
    final images = <({String name, String file})>[];
    final rejected = <RejectedFile>[];
    for (final incoming in files) {
      switch (await _save(incoming)) {
        case Failure(:final reason):
          rejected.add(RejectedFile(name: incoming.name, reason: reason));
        case Success(
          value: (type: _FileType.pdf, :final file, :final pageCount),
        ):
          contents.add(
            ServiceFile.pdf(
              id: newId(),
              name: incoming.name,
              file: file,
              pageCount: pageCount,
            ),
          );
        case Success(:final value):
          images.add((name: incoming.name, file: value.file));
      }
    }
    if (images.isNotEmpty) {
      images.sort(
        (one, other) => _orderOf(one.name).compareTo(_orderOf(other.name)),
      );
      contents.add(ServiceFile.images(id: newId(), images: images));
    }
    return AddedFiles(contents: contents, rejected: rejected);
  }

  Future<Result<_Saved, FileFailure>> _save(IncomingFile incoming) async {
    final Uint8List bytes;
    try {
      bytes = await incoming.read();
    } on Object {
      return const Failure(FileFailure.unreadable);
    }
    final type = _FileType.of(bytes);
    if (type == null) return const Failure(FileFailure.unsupported);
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
        return await _saves(file, bytes)
            ? Success((type: type, file: file, pageCount: pageCount))
            : const Failure(FileFailure.notSaved);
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
