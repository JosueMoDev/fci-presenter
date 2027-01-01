import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:core/core.dart';

class PictureCodec {
  const new();

  Future<ui.Image?> decode(Uint8List bytes, ui.Size within) async {
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(bytes),
      getTargetSize: (width, height) {
        final scale = min(within.width / width, within.height / height);
        return scale >= 1
            ? const ui.TargetImageSize()
            : ui.TargetImageSize(
                width: (width * scale).ceil(),
                height: (height * scale).ceil(),
              );
      },
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  Future<ui.Image> fromPixels(PagePixels page) {
    final image = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      page.bgra,
      page.width,
      page.height,
      ui.PixelFormat.bgra8888,
      image.complete,
    );
    return image.future;
  }
}
