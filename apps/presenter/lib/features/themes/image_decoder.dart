import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef DecodeImage = Future<ui.Image?> Function(Uint8List bytes);

final Provider<DecodeImage> decodeImageProvider = Provider(
  (_) => decodeForOutputs,
);

const _largestOutput = ui.Size(3840, 2160);

Future<ui.Image?> decodeForOutputs(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(bytes),
      getTargetSize: (width, height) {
        final scale = max(
          _largestOutput.width / width,
          _largestOutput.height / height,
        );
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
  } on Exception {
    return null;
  }
}
