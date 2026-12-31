import 'dart:typed_data';

class IncomingFile {
  const new({required this.name, required this.read});

  final String name;
  final Future<Uint8List> Function() read;
}
