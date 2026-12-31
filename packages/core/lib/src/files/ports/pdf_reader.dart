import 'dart:typed_data';

import 'package:core/src/files/domain/file_failure.dart';
import 'package:core/src/shared/result.dart';

typedef PagePixels = ({int width, int height, Uint8List bgra});

abstract interface class PdfReader {
  Future<Result<PdfPages, FileFailure>> open(Uint8List bytes);
}

abstract interface class PdfPages {
  int get count;

  Future<PagePixels?> draw(
    int page, {
    required int maxWidth,
    required int maxHeight,
  });

  Future<void> close();
}
