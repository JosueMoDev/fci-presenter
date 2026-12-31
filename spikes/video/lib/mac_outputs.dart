import 'dart:async';
import 'dart:io';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiview_desktop/multiview_desktop.dart';
import 'package:video_player/video_player.dart';
import 'package:video_spike/outputs.dart';
import 'package:video_spike/video_stage.dart';

class MacOutputs implements Outputs {
  new() {
    SchedulerBinding.instance.addTimingsCallback(_timings.addAll);
  }

  static const _folder = String.fromEnvironment('MUESTRAS');
  static const _slowFrame = Duration(milliseconds: 34);

  final ValueNotifier<VideoPlayerController?> _shown = ValueNotifier(null);
  final List<FrameTiming> _timings = [];
  final Stopwatch _watch = Stopwatch();

  @override
  Future<List<Uri>> samples() async => [
    for (final file in Directory(_folder).listSync().whereType<File>())
      if (_isVideo(file.uri.pathSegments.last)) file.uri,
  ]..sort((one, other) => one.path.compareTo(other.path));

  bool _isVideo(String name) =>
      !name.startsWith('.') &&
      ['.mp4', '.mov', '.m4v'].any(name.toLowerCase().endsWith);

  @override
  Future<Uri?> convert(Uri sample) async => null;

  @override
  Future<void> open() async {
    for (final number in [1, 2]) {
      unawaited(
        openWindow(
          (_, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            home: ValueListenableBuilder(
              valueListenable: _shown,
              builder: (_, controller, _) => VideoStage(controller),
            ),
          ),
          options: WindowOptions(
            title: 'Salida $number',
            size: const Size(800, 450),
          ),
        ),
      );
    }
    await Future<void>.delayed(const Duration(seconds: 1));
  }

  @override
  void show(VideoPlayerController? controller, Uri? video) =>
      _shown.value = controller;

  @override
  void startMeasuring() {
    _timings.clear();
    _watch
      ..reset()
      ..start();
  }

  @override
  String measured() {
    final slow = _timings.where((it) => it.totalSpan > _slowFrame).length;
    final rate = _timings.length * 1000 / _watch.elapsedMilliseconds;
    return '${rate.round()} dibujos/s, $slow lentos, '
        '${ProcessInfo.currentRss ~/ (1024 * 1024)} MB';
  }
}
