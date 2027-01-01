import 'dart:typed_data';

const _markStart = 4;
const _brandStart = 8;
const _brandEnd = 12;
const _mark = 'ftyp';
const _quickTime = 'qt  ';
const _imageBrands = {
  'heic', 'heix', 'heim', 'heis', 'hevc', 'hevx', //
  'mif1', 'msf1', 'avif', 'avis',
};

String? videoExtensionOf(Uint8List head) {
  if (head.length < _brandEnd) return null;
  final mark = String.fromCharCodes(head, _markStart, _brandStart);
  final brand = String.fromCharCodes(head, _brandStart, _brandEnd);
  if (mark != _mark || _imageBrands.contains(brand)) return null;
  return brand == _quickTime ? 'mov' : 'mp4';
}
