import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

const _outputWidth = 1920;

Future<ui.Image> renderPage(PdfPage page) async {
  final height = _outputWidth * page.height / page.width;
  final picture = await page.renderForDisplay(
    fullWidth: _outputWidth.toDouble(),
    fullHeight: height,
    backgroundColor: 0xFFFFFFFF,
  );
  if (picture == null) throw StateError('La pagina no se dibujo');
  return picture;
}

Future<void> runPdfChecks(void Function(String line) report) async {
  try {
    await pdfrxFlutterInitialize();
    await _checkLongDocument(report);
    await _checkRejected('clave.pdf', report);
    await _checkRejected('danado.pdf', report);
    report('FIN');
  } on Object catch (error) {
    report('FALLO $error');
  }
}

Future<Uint8List> _read(String name) async {
  final data = await rootBundle.load('assets/$name');
  return Uint8List.fromList(data.buffer.asUint8List());
}

Future<void> _checkLongDocument(void Function(String line) report) async {
  final watch = Stopwatch()..start();
  final document = await PdfDocument.openData(await _read('largo.pdf'));
  report(
    'OK    abre ${document.pages.length} paginas en '
    '${watch.elapsedMilliseconds} ms',
  );
  final times = <int>[];
  for (final page in document.pages) {
    final pageWatch = Stopwatch()..start();
    final picture = await renderPage(page);
    times.add(pageWatch.elapsedMilliseconds);
    if (picture.width != _outputWidth) {
      report('FALLO ancho ${picture.width}');
    }
    picture.dispose();
  }
  await document.dispose();
  times.sort();
  report(
    'OK    dibuja 200 paginas a $_outputWidth: mediana '
    '${times[times.length ~/ 2]} ms, peor ${times.last} ms',
  );
}

Future<void> _checkRejected(
  String name,
  void Function(String line) report,
) async {
  try {
    final document = await PdfDocument.openData(await _read(name));
    await document.dispose();
    report('FALLO $name se abrio');
  } on PdfPasswordException {
    report('OK    $name pide contrasena');
  } on Object catch (error) {
    report('OK    $name se rechaza: ${error.runtimeType}');
  }
}
