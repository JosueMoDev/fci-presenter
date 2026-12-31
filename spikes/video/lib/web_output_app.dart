import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:video_spike/sync_message.dart';
import 'package:video_spike/video_stage.dart';
import 'package:video_spike/web_page.dart';
import 'package:web/web.dart' as web;

class WebOutputApp extends StatefulWidget {
  const new({required this.name, super.key});

  final String name;

  @override
  State<WebOutputApp> createState() => _WebOutputAppState();
}

class _WebOutputAppState extends State<WebOutputApp> {
  static const _tooFar = 300;
  static const _noticeable = 25;

  final web.BroadcastChannel _orders = web.BroadcastChannel('orders');
  final web.BroadcastChannel _reports = web.BroadcastChannel('reports');
  VideoPlayerController? _controller;
  String? _video;

  @override
  void initState() {
    super.initState();
    listenTo(_orders, (text) => unawaited(_follow(SyncMessage.fromText(text))));
  }

  @override
  void dispose() {
    _orders.close();
    _reports.close();
    unawaited(_controller?.dispose());
    super.dispose();
  }

  Future<void> _follow(SyncMessage order) async {
    if (order.video != _video) {
      await _load(order.video);
      return;
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (order.isPlaying != controller.value.isPlaying) {
      await (order.isPlaying ? controller.play() : controller.pause());
    }
    final own = await controller.position;
    if (own == null || controller != _controller) return;
    final target = order.positionAt(now());
    final drift = own.inMilliseconds - target;
    if (drift.abs() > _tooFar || (!order.isPlaying && drift != 0)) {
      await controller.seekTo(Duration(milliseconds: target));
    } else {
      await controller.setPlaybackSpeed(
        drift.abs() < _noticeable
            ? 1
            : drift > 0
            ? 0.95
            : 1.05,
      );
    }
    if (order.isPlaying) _report(drift);
  }

  Future<void> _load(String? video) async {
    _video = video;
    final old = _controller;
    setState(() => _controller = null);
    await old?.dispose();
    if (video == null) return;
    final next = VideoPlayerController.networkUrl(Uri.parse(video));
    try {
      await next.initialize();
      await next.setVolume(0);
    } on Object {
      await next.dispose();
      return;
    }
    if (_video != video || !mounted) {
      await next.dispose();
      return;
    }
    setState(() => _controller = next);
  }

  void _report(int drift) {
    final frames = videoFrames();
    _reports.postMessage(
      jsonEncode({
        'output': widget.name,
        'drift': drift,
        'total': frames.total,
        'dropped': frames.dropped,
      }).toJS,
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: VideoStage(_controller),
  );
}
