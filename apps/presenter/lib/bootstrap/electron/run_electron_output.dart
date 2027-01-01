import 'dart:ui' as ui;

import 'package:display/electron.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/electron/bundle_files.dart';
import 'package:presenter/bootstrap/electron/electron_output.dart';
import 'package:presenter/bootstrap/pdfrx_reader.dart';
import 'package:presenter/bootstrap/player_clip.dart';
import 'package:presenter/output/picture_cache.dart';
import 'package:presenter/output/picture_loader.dart';

const _defaultSize = ui.Size(1920, 1080);

Future<void> runElectronOutput(Shell shell) async {
  await loadSerifFont();
  final loader = PictureLoader(
    read: readStoredImage,
    reader: const PdfrxReader(),
  );
  final pictures = PictureCache(
    load: (picture) => loader.load(picture, _windowSize()),
  );
  runApp(
    WidgetsApp(
      color: const Color(0xFF000000),
      debugShowCheckedModeBanner: false,
      builder: (_, _) => ElectronOutput(
        shell: shell,
        loadImage: readStoredImage,
        pictures: pictures,
        openVideo: (file) => PlayerClip.open(storedFileAddress(file)),
      ),
    ),
  );
}

ui.Size _windowSize() {
  final size =
      WidgetsBinding.instance.platformDispatcher.views.first.physicalSize;
  return size.isEmpty ? _defaultSize : size;
}
