import 'dart:typed_data';

abstract interface class BibleFiles {
  Future<Set<String>> names();

  Future<Uint8List> read(String name);
}
