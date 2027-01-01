import 'dart:io';

import 'package:flutter/services.dart';
import 'package:presenter/design_system/app_theme.dart';

Future<void> loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final folder = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$folder/Roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();

  final interface = FontLoader(AppTheme.family);
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Inter-$weight.ttf').readAsBytesSync();
    interface.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await interface.load();
}
