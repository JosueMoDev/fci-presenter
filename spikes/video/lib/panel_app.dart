import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:video_spike/outputs.dart';
import 'package:video_spike/video_stage.dart';

class PanelApp extends StatefulWidget {
  const new({required this.outputs, super.key});

  final Outputs outputs;

  @override
  State<PanelApp> createState() => _PanelAppState();
}

class _PanelAppState extends State<PanelApp> {
  static const _longestPlay = Duration(seconds: 7);
  static const _patience = Duration(seconds: 12);

  final List<String> _lines = [];
  List<Uri> _samples = const [];
  VideoPlayerController? _controller;
  bool _isExamining = true;

  Outputs get _outputs => widget.outputs;

  @override
  void initState() {
    super.initState();
    unawaited(_examine());
  }

  Future<void> _examine() async {
    try {
      _samples = await _outputs.samples();
      _report('${_samples.length} videos de muestra');
      await _outputs.open();
      final toConvert = <Uri>[];
      for (final sample in _samples) {
        final hasOpened = await _examineSample(sample);
        if (!hasOpened || _nameOf(sample).startsWith('3-')) {
          toConvert.add(sample);
        }
      }
      for (final sample in toConvert) {
        await _examineConversion(sample);
      }
    } on Object catch (error) {
      _report('FALLO la prueba: $error');
    }
    await _close();
    _report('FIN. Ahora elige un video y prueba los controles.');
    setState(() => _isExamining = false);
  }

  Future<void> _examineConversion(Uri sample) async {
    final name = _nameOf(sample);
    _report('Convirtiendo $name...');
    final watch = Stopwatch()..start();
    try {
      final converted = await _outputs.convert(sample);
      if (converted == null)
        return _report('      no hace falta en esta versión');
      _report('      convertido en ${watch.elapsedMilliseconds / 1000} s');
      await _examineSample(converted);
    } on Object catch (error) {
      _report('      NO SE PUDO convertir: ${'$error'.split('\n').first}');
    }
  }

  Future<bool> _examineSample(Uri sample) async {
    final name = _nameOf(sample);
    try {
      final watch = Stopwatch()..start();
      final controller = await _open(sample);
      final size = controller.value.size;
      _report(
        'OK    $name: abre en ${watch.elapsedMilliseconds} ms, '
        '${size.width.round()} x ${size.height.round()}, '
        '${controller.value.duration.inMilliseconds / 1000} s',
      );
      await controller.play();
      await Future<void>.delayed(controller.value.duration * 0.1);
      await _measurePlaying(controller);
      await _measureSeek(controller);
      await controller.pause();
      final paused = await controller.position;
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final later = await controller.position;
      final moved =
          ((later ?? Duration.zero) - (paused ?? Duration.zero)).inMilliseconds;
      _report('      pausa: ${moved.abs() < 60 ? 'bien' : 'avanzó $moved ms'}');
      return true;
    } on Object catch (error) {
      _report('NO ABRE  $name: ${'$error'.split('\n').first}');
      return false;
    }
  }

  Future<void> _measurePlaying(VideoPlayerController controller) async {
    _outputs.startMeasuring();
    final watch = Stopwatch()..start();
    final start = await controller.position ?? Duration.zero;
    final half = controller.value.duration * 0.5;
    await Future<void>.delayed(half < _longestPlay ? half : _longestPlay);
    final end = await controller.position ?? Duration.zero;
    final percent =
        (end - start).inMilliseconds * 100 ~/ watch.elapsedMilliseconds;
    _report('      avanza al $percent %; ${_outputs.measured()}');
  }

  Future<void> _measureSeek(VideoPlayerController controller) async {
    const step = Duration(milliseconds: 100);
    final target = controller.value.duration * 0.7;
    final watch = Stopwatch()..start();
    await controller.seekTo(target);
    while (watch.elapsed < _patience) {
      final position = await controller.position ?? Duration.zero;
      if (position >= target + step && position < target + _patience) {
        final waited = watch.elapsed - (position - target);
        _report('      salta en ${waited.inMilliseconds} ms');
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    _report('      FALLO al saltar');
  }

  Future<VideoPlayerController> _open(Uri sample) async {
    await _close();
    final controller = VideoPlayerController.networkUrl(sample);
    try {
      await controller.initialize().timeout(_patience);
    } on Object {
      unawaited(controller.dispose());
      rethrow;
    }
    if (mounted) setState(() => _controller = controller);
    _outputs.show(controller, sample);
    return controller;
  }

  Future<void> _close() async {
    final old = _controller;
    _outputs.show(null, null);
    if (mounted) setState(() => _controller = null);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await old?.dispose();
  }

  Future<void> _choose(Uri sample) async {
    try {
      final controller = await _open(sample);
      await controller.play();
    } on Object catch (error) {
      _report('NO ABRE  ${_nameOf(sample)}: ${'$error'.split('\n').first}');
    }
  }

  void _report(String line) {
    debugPrint('VIDEO $line');
    if (mounted) setState(() => _lines.add(line));
  }

  String _nameOf(Uri sample) => Uri.decodeComponent(sample.pathSegments.last);

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Expanded(flex: 3, child: VideoStage(_controller)),
            if (_controller case final controller?) _controls(controller),
            if (!_isExamining)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final sample in _samples)
                    OutlinedButton(
                      onPressed: () => unawaited(_choose(sample)),
                      child: Text(_nameOf(sample)),
                    ),
                ],
              ),
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                reverse: true,
                child: SelectableText(_lines.join('\n')),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _controls(VideoPlayerController controller) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (_, value, _) {
      void skip(int seconds) => unawaited(
        controller.seekTo(value.position + Duration(seconds: seconds)),
      );
      final length = value.duration.inMilliseconds.toDouble();
      return Row(
        spacing: 8,
        children: [
          TextButton(onPressed: () => skip(-5), child: const Text('-5 s')),
          FilledButton(
            onPressed: () => unawaited(
              value.isPlaying ? controller.pause() : controller.play(),
            ),
            child: Text(value.isPlaying ? 'Pausar' : 'Reproducir'),
          ),
          TextButton(onPressed: () => skip(5), child: const Text('+5 s')),
          Expanded(
            child: Slider(
              max: length,
              value: value.position.inMilliseconds.toDouble().clamp(0, length),
              onChanged: (to) => unawaited(
                controller.seekTo(Duration(milliseconds: to.round())),
              ),
            ),
          ),
          Text('${value.position.inSeconds} / ${value.duration.inSeconds} s'),
          SizedBox(
            width: 120,
            child: Slider(
              value: value.volume,
              onChanged: (to) => unawaited(controller.setVolume(to)),
            ),
          ),
        ],
      );
    },
  );
}
