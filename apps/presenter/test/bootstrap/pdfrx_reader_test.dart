import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:presenter/bootstrap/pdfrx_reader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Pdfrx.cacheDirectoryPath = Directory.systemTemp.path;

  Uint8List fixture(String name) =>
      File('test/fixtures/$name.pdf').readAsBytesSync();

  test('033 CA-05 draws the page whole and in proportion', () async {
    final opened = await const PdfrxReader().open(fixture('three_pages'));
    if (opened is! Success<PdfPages, FileFailure>) return fail('Not opened');
    final pages = opened.value;
    expect(pages.count, 3);
    final wide = await pages.draw(2, maxWidth: 1920, maxHeight: 1200);
    expect((wide?.width, wide?.height), (1920, 1080));
    expect(wide?.bgra, hasLength(1920 * 1080 * 4));
    final low = await pages.draw(3, maxWidth: 2560, maxHeight: 720);
    expect((low?.width, low?.height), (1280, 720));
    await pages.close();
  });

  test('033 CA-07 tells a locked file from a damaged one', () async {
    for (final (name, reason) in [
      ('locked', FileFailure.needsPassword),
      ('damaged', FileFailure.damaged),
    ]) {
      final opened = await const PdfrxReader().open(fixture(name));
      if (opened is! Failure<PdfPages, FileFailure>) return fail('It opened');
      expect(opened.reason, reason);
    }
  });
}
