import 'dart:typed_data';

class IncomingFile {
  const new({required this.name, required this.read, this._readParts});

  final String name;
  final Future<Uint8List> Function() read;
  final Stream<Uint8List> Function()? _readParts;

  Stream<Uint8List> parts() => _readParts?.call() ?? Stream.fromFuture(read());
}
