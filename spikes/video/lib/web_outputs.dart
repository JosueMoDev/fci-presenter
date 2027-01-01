import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:math';

import 'package:video_player/video_player.dart';
import 'package:video_spike/outputs.dart';
import 'package:video_spike/sync_message.dart';
import 'package:video_spike/web_page.dart';
import 'package:web/web.dart' as web;

class WebOutputs implements Outputs {
  static const _beat = Duration(milliseconds: 250);

  final web.BroadcastChannel _orders = web.BroadcastChannel('orders');
  final web.BroadcastChannel _reports = web.BroadcastChannel('reports');
  final List<int> _drifts = [];
  final Map<String, ({int total, int dropped})> _frames = {};
  final Map<String, ({int total, int dropped})> _framesBefore = {};
  VideoPlayerController? _controller;
  Uri? _video;

  @override
  Future<List<Uri>> samples() async {
    final response = await web.window.fetch('/__muestras'.toJS).toDart;
    final names = jsonDecode((await response.text().toDart).toDart) as List;
    return [
      for (final name in names.cast<String>())
        Uri.base.resolve('/__muestras/${Uri.encodeComponent(name)}'),
    ];
  }

  @override
  Future<Uri?> convert(Uri sample) async {
    final name = Uri.encodeComponent(sample.pathSegments.last);
    final response = await web.window.fetch('/__convertir/$name'.toJS).toDart;
    final json = jsonDecode(
      (await response.text().toDart).toDart,
    ) as Map<String, Object?>;
    final video = json['video'] as String?;
    if (video == null) throw StateError('${json['error']}');
    return Uri.base.resolve(video);
  }

  @override
  Future<void> open() async {
    listenTo(_reports, _receive);
    Timer.periodic(_beat, (_) => unawaited(_send()));
    await Future<void>.delayed(const Duration(seconds: 3));
  }

  @override
  void show(VideoPlayerController? controller, Uri? video) {
    _controller?.removeListener(_onChange);
    _controller = controller;
    _video = video;
    controller?.addListener(_onChange);
    unawaited(_send());
  }

  bool _wasPlaying = false;

  void _onChange() {
    final isPlaying = _controller?.value.isPlaying ?? false;
    if (isPlaying == _wasPlaying) return;
    _wasPlaying = isPlaying;
    unawaited(_send());
  }

  Future<void> _send() async {
    final controller = _controller;
    final position = await controller?.position;
    if (controller != _controller) return;
    _orders.postMessage(
      SyncMessage(
        video: controller == null ? null : _video?.toString(),
        isPlaying: controller?.value.isPlaying ?? false,
        position: position?.inMilliseconds ?? 0,
        sentAt: now(),
      ).toText().toJS,
    );
  }

  void _receive(String text) {
    final json = jsonDecode(text) as Map<String, Object?>;
    final drift = json['drift'] as num?;
    if (drift != null) _drifts.add(drift.toInt().abs());
    _frames['${json['output']}'] = (
      total: (json['total'] as num? ?? 0).toInt(),
      dropped: (json['dropped'] as num? ?? 0).toInt(),
    );
  }

  @override
  void startMeasuring() {
    _drifts.clear();
    _framesBefore
      ..clear()
      ..addAll(_frames)
      ..['panel'] = videoFrames();
  }

  @override
  String measured() {
    _frames['panel'] = videoFrames();
    final lost = [
      for (final MapEntry(key: name, value: frames) in _frames.entries)
        '$name perdió ${_since(name, frames)}',
    ];
    final sorted = [..._drifts]..sort();
    final drift = sorted.isEmpty
        ? 'sin datos'
        : 'medio ${sorted[sorted.length ~/ 2]} ms, '
              'peor ${sorted.reduce(max)} ms';
    return 'desfase $drift; ${lost.join(', ')}';
  }

  String _since(String name, ({int total, int dropped}) frames) {
    final before = _framesBefore[name] ?? (total: 0, dropped: 0);
    return '${frames.dropped - before.dropped} de '
        '${frames.total - before.total}';
  }
}
