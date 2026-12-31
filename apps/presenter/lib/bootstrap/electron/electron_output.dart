import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:display/electron.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/features/themes/image_decoder.dart';
import 'package:presenter/output/output_view.dart';

typedef LoadOutputImage = Future<Uint8List?> Function(String name);

class ElectronOutput extends StatefulWidget {
  const new({
    required this.shell,
    required this.loadImage,
    this.decodeImage = decodeForOutputs,
    super.key,
  });

  final Shell shell;
  final LoadOutputImage loadImage;
  final DecodeImage decodeImage;

  @override
  State<ElectronOutput> createState() => _ElectronOutputState();
}

class _ElectronOutputState extends State<ElectronOutput> {
  late final StreamSubscription<ShellMessage> _messages;
  OutputContent? _content;
  String? _imageName;
  String? _requestedImage;
  ui.Image? _image;
  bool _hasPainted = false;

  @override
  void initState() {
    super.initState();
    _messages = widget.shell.messages.listen((message) {
      if (message.name == 'content') _receive(message.argument);
    });
    widget.shell.send('ready');
  }

  @override
  void dispose() {
    unawaited(_messages.cancel());
    _image?.dispose();
    super.dispose();
  }

  void _receive(Object? json) {
    final content = OutputContent.fromJson(json);
    setState(() => _content = content);
    unawaited(_changeImage(content.imageName));
  }

  Future<void> _changeImage(String? name) async {
    if (name != _requestedImage) {
      _requestedImage = name;
      final image = name == null ? null : await _load(name);
      if (!mounted || name != _requestedImage) return image?.dispose();
      final previous = _image;
      setState(() {
        _image = image;
        _imageName = name;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
    }
    if (_imageName == _requestedImage) _reportPainted();
  }

  Future<ui.Image?> _load(String name) async {
    final bytes = await widget.loadImage(name);
    return bytes == null ? null : await widget.decodeImage(bytes);
  }

  void _reportPainted() {
    if (_hasPainted) return;
    _hasPainted = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => widget.shell.send('painted'))
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => switch (_content) {
    null => const ColoredBox(color: Color(0xFF000000)),
    final content => OutputView(
      state: content.projection,
      background: content.background,
      image: _image,
      theme: content.theme,
      textSize: content.textSize,
      imageShade: content.imageShade,
    ),
  };
}
