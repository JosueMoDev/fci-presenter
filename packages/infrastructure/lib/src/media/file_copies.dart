import 'dart:io';
import 'dart:typed_data';

String nameOf(String path) => path.split(Platform.pathSeparator).last;

Future<bool> hasSameContent(File one, File other) async {
  if (await one.length() != await other.length()) return false;
  final first = await one.open();
  try {
    final second = await other.open();
    try {
      return await _hasSameBytes(first, second);
    } finally {
      await second.close();
    }
  } finally {
    await first.close();
  }
}

Future<bool> _hasSameBytes(RandomAccessFile one, RandomAccessFile other) async {
  const chunk = 1 << 18;
  while (true) {
    final first = await one.read(chunk);
    final second = await other.read(chunk);
    if (first.length != second.length) return false;
    if (first.isEmpty) return true;
    if (!_isEqual(first, second)) return false;
  }
}

bool _isEqual(Uint8List first, Uint8List second) {
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

Future<({String name, bool isNew})> copyWithoutReplacing(
  File source,
  String folder, {
  void Function(File created)? onCreated,
}) async {
  final name = nameOf(source.path);
  final dot = name.lastIndexOf('.');
  final base = dot > 0 ? name.substring(0, dot) : name;
  final extension = dot > 0 ? name.substring(dot) : '';
  for (var number = 1; ; number++) {
    final candidate = number == 1 ? name : '$base ($number)$extension';
    final target = File('$folder/$candidate');
    if (FileSystemEntity.typeSync(target.path) !=
        FileSystemEntityType.notFound) {
      final isSame =
          FileSystemEntity.isFileSync(target.path) &&
          await hasSameContent(source, target);
      if (isSame) return (name: candidate, isNew: false);
      continue;
    }
    await target.create(exclusive: true);
    onCreated?.call(target);
    await source.copy(target.path);
    if (!await hasSameContent(source, target)) {
      throw FileSystemException('The copy is different', target.path);
    }
    return (name: candidate, isNew: true);
  }
}
