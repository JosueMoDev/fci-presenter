import 'dart:io';

import 'package:flutter/services.dart';

Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final folder = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$folder/Roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
