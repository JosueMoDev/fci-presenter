import 'dart:async';
import 'dart:ui' as ui;

import 'package:desktop_drop/desktop_drop.dart';
import 'package:files_spike/pdf_check.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

class SpikeApp extends StatefulWidget {
  const new({super.key});

  @override
  State<SpikeApp> createState() => _SpikeAppState();
}

class _SpikeAppState extends State<SpikeApp> {
  final _lines = <String>[];
  ui.Image? _picture;

  @override
  void initState() {
    super.initState();
    unawaited(runPdfChecks(_report));
  }

  @override
  void dispose() {
    _picture?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: Scaffold(
      body: DropTarget(
        onDragDone: _receive,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              const Text('Arrastra aqui un PDF o varias imagenes'),
              Expanded(
                child: ColoredBox(
                  color: Colors.black,
                  child: RawImage(image: _picture, fit: BoxFit.contain),
                ),
              ),
              SelectableText(_lines.join('\n')),
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _receive(DropDoneDetails details) async {
    for (final item in details.files) {
      final watch = Stopwatch()..start();
      try {
        final bytes = await item.readAsBytes();
        final picture = item.name.toLowerCase().endsWith('.pdf')
            ? await _firstPage(bytes)
            : await _decode(bytes);
        _show(picture);
        _report(
          'OK    soltado ${item.name}: ${bytes.length ~/ 1024} KB, '
          'ruta ${item.path.isEmpty ? 'no' : 'si'}, '
          '${watch.elapsedMilliseconds} ms',
        );
      } on Object catch (error) {
        _report('FALLO ${item.name}: $error');
      }
    }
  }

  Future<ui.Image> _firstPage(Uint8List bytes) async {
    final document = await PdfDocument.openData(bytes);
    try {
      return await renderPage(document.pages.first);
    } finally {
      await document.dispose();
    }
  }

  Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  void _show(ui.Image picture) {
    if (!mounted) return picture.dispose();
    final old = _picture;
    setState(() => _picture = picture);
    old?.dispose();
  }

  void _report(String line) {
    debugPrint('SPIKE $line');
    if (mounted) setState(() => _lines.add(line));
  }
}
