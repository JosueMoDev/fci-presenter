import 'package:display/electron_js.dart';
import 'package:flutter/services.dart';

const _imagesFolder = '__images';
const _pickedFolder = '__picked';
const _fontsFolder = '__fonts';
const _serifFamily = 'Georgia';
const _serifFiles = ['Georgia.ttf', 'Georgia Bold.ttf'];

String pickedFileUrl(String id) => _urlOf(_pickedFolder, id);

Future<Uint8List?> readStoredImage(String name) =>
    fetchBytes(_urlOf(_imagesFolder, name));

Uri storedFileAddress(String name) => Uri.parse(_urlOf(_imagesFolder, name));

Future<void> loadSerifFont() async {
  final loader = FontLoader(_serifFamily);
  for (final file in _serifFiles) {
    final bytes = await fetchBytes(_urlOf(_fontsFolder, file));
    if (bytes == null) continue;
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

String _urlOf(String folder, String name) =>
    Uri.base.resolve('/$folder/${Uri.encodeComponent(name)}').toString();
