import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:display/electron.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/features/themes/image_decoder.dart';
import 'package:presenter/output/output_video.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/picture_cache.dart';
import 'package:presenter/output/video_clip.dart';
import 'package:presenter/output/video_follower.dart';

typedef LoadOutputImage = Future<Uint8List?> Function(String name);

class ElectronOutput extends StatefulWidget {
  const new({
    required this.shell,
    required this.loadImage,
    this.decodeImage = decodeForOutputs,
    this.pictures,
    this.openVideo = _openNothing,
    super.key,
  });

  final Shell shell;
  final LoadOutputImage loadImage;
  final DecodeImage decodeImage;
  final PictureCache? pictures;
  final Future<VideoClip?> Function(String file) openVideo;

  static Future<VideoClip?> _openNothing(String file) async => null;

  @override
  State<ElectronOutput> createState() => _ElectronOutputState();
}

class _ElectronOutputState extends State<ElectronOutput> {
  late final StreamSubscription<ShellMessage> _messages;
  late final _video = VideoFollower(open: widget.openVideo);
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
    _video.dispose();
    _image?.dispose();
    super.dispose();
  }

  void _receive(Object? json) {
    final content = OutputContent.fromJson(json);
    setState(() => _content = content);
    unawaited(_video.follow(content.video));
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
    if (_imageName == _requestedImage) await _reportPainted();
  }

  Future<ui.Image?> _load(String name) async {
    final bytes = await widget.loadImage(name);
    return bytes == null ? null : await widget.decodeImage(bytes);
  }

  Future<void> _reportPainted() async {
    if (_hasPainted) return;
    _hasPainted = true;
    final picture = _content?.projection.liveFragment?.picture;
    if (picture != null) {
      await widget.pictures?.prepare(picture, isWanted: () => mounted);
      if (!mounted) return;
    }
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => widget.shell.send('painted'))
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => switch (_content) {
    null => const ColoredBox(color: Color(0xFF000000)),
    final content => ValueListenableBuilder(
      valueListenable: _video.clip,
      builder: (_, clip, _) => OutputView(
        state: content.projection,
        video: clip == null ? null : OutputVideo(clip: clip),
        pictures: widget.pictures,
        animation: content.animation,
        background: content.background,
        image: _image,
        fadesImage: content.fadesImage,
        motion: content.motion,
        theme: content.theme,
        textSize: content.textSize,
        imageShade: content.imageShade,
      ),
    ),
  };
}
