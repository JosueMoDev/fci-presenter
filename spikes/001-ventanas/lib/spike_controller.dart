import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart' hide Display;
import 'package:windows_spike/output_view.dart';

const sampleLines = [
  'Primera línea de ejemplo\nque ocupa dos renglones',
  'Segunda línea de ejemplo',
  'Tercera línea, con tildes: corazón, canción',
  'Cuarta línea de ejemplo',
  'Quinta y última línea',
];

typedef OutputDisplay = ({
  String id,
  String name,
  int width,
  int height,
  bool hasOperator,
});

class SpikeController extends ChangeNotifier {
  new() {
    _channel.setMethodCallHandler(_onNativeCall);
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  static const _channel = MethodChannel('spike/outputs');

  final live = ValueNotifier<int?>(null);
  final Map<String, int> _windowIdByDisplay = {};
  final Map<int, DateTime> _clickByFrame = {};
  final List<double> _latencies = [];

  List<OutputDisplay> displays = const [];
  String report = 'Sin mediciones todavía';
  bool busy = false;

  bool isOpen(String displayId) => _windowIdByDisplay.containsKey(displayId);

  Future<void> loadDisplays() async =>
      _setDisplays(await _channel.invokeListMethod<Object?>('displays'));

  void project(int index) {
    final clickedAt = DateTime.now();
    live.value = index;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _clickByFrame[PlatformDispatcher.instance.frameData.frameNumber] =
          clickedAt;
    });
  }

  void projectLineNumber(int number) {
    if (number >= 1 && number <= sampleLines.length) project(number - 1);
  }

  void move(int step) {
    final next = (live.value ?? (step > 0 ? -1 : sampleLines.length)) + step;
    if (next >= 0 && next < sampleLines.length) project(next);
  }

  Future<void> toggle(String displayId) => _exclusively(
    () => isOpen(displayId) ? _close(displayId) : _open(displayId),
  );

  Future<void> measureLatency() => _exclusively(() async {
    _latencies.clear();
    for (var change = 0; change < 100; change++) {
      project(((live.value ?? 0) + 1) % sampleLines.length);
      await SchedulerBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final sorted = [..._latencies]..sort();
    final onTime = sorted.where((milliseconds) => milliseconds < 100).length;
    _report(
      sorted.isEmpty
          ? 'CA-04: sin datos'
          : 'CA-04: $onTime de ${sorted.length} cambios en menos de 100 ms. '
                'Mediana ${sorted[sorted.length ~/ 2].toStringAsFixed(1)} ms, '
                'máximo ${sorted.last.toStringAsFixed(1)} ms, '
                '${_windowIdByDisplay.length} salidas abiertas',
    );
  });

  Future<void> measureMemory(String displayId) => _exclusively(() async {
    if (isOpen(displayId)) await _close(displayId);
    final samples = <int>[_residentMegabytes()];
    for (var cycle = 1; cycle <= 50; cycle++) {
      await _open(displayId);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await _close(displayId);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (cycle % 10 == 0) samples.add(_residentMegabytes());
    }
    _report('CA-09: memoria cada 10 ciclos: ${samples.join(', ')} MB');
  });

  int _residentMegabytes() => ProcessInfo.currentRss ~/ (1024 * 1024);

  Future<void> _open(String displayId) async {
    final operatorFocus = FocusManager.instance.primaryFocus;
    final created = Completer<int>();
    unawaited(
      openWindow(
        (context, id) {
          if (!created.isCompleted) created.complete(id);
          return OutputView(live: live);
        },
        options: const WindowOptions(
          title: 'Salida',
          showOnInit: false,
          backgroundColor: Color(0xFF000000),
        ),
      ),
    );
    final id = await created.future.timeout(const Duration(seconds: 5));
    await SchedulerBinding.instance.endOfFrame;
    _windowIdByDisplay[displayId] = id;
    await _channel.invokeMethod<void>('present', {
      'viewId': MultiViewDesktop.fromId(id).internalViewId,
      'displayId': displayId,
    });
    await SchedulerBinding.instance.endOfFrame;
    operatorFocus?.requestFocus();
  }

  Future<void> _close(String displayId) async {
    final id = _windowIdByDisplay.remove(displayId);
    if (id == null) return;
    final window = MultiViewDesktop.fromId(id);
    await _channel.invokeMethod<void>('forget', {
      'viewId': window.internalViewId,
    });
    await window.closeWindow();
  }

  Future<void> _exclusively(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await action();
    } on Object catch (error) {
      _report('Error: $error');
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void _report(String text) {
    report = text;
    stdout.writeln(text);
    notifyListeners();
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (call.method != 'displaysChanged') return;
    final arguments = call.arguments;
    if (arguments is List<Object?>) _setDisplays(arguments);
  }

  void _setDisplays(List<Object?>? raw) {
    displays = [
      for (final item in raw ?? const <Object?>[])
        if (item case {
          'id': final String id,
          'name': final String name,
          'width': final int width,
          'height': final int height,
          'hasOperator': final bool hasOperator,
        })
          (
            id: id,
            name: name,
            width: width,
            height: height,
            hasOperator: hasOperator,
          ),
    ];
    stdout.writeln('CA-01: $displays');
    notifyListeners();
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      final clickedAt = _clickByFrame.remove(timing.frameNumber);
      if (clickedAt == null) continue;
      final finished = timing.timestampInMicroseconds(
        FramePhase.rasterFinishWallTime,
      );
      _latencies.add((finished - clickedAt.microsecondsSinceEpoch) / 1000);
    }
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    live.dispose();
    super.dispose();
  }
}
