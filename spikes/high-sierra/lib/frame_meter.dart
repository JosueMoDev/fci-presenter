import 'package:flutter/scheduler.dart';

class FrameMeter {
  final List<double> _intervals = [];
  Duration? _previous;

  void add(Duration elapsed) {
    final previous = _previous;
    if (previous != null) {
      _intervals.add((elapsed - previous).inMicroseconds / 1000);
    }
    _previous = elapsed;
  }

  Map<String, Object?> summarize() {
    if (_intervals.isEmpty) return {'type': 'measured', 'frames': 0};
    final sorted = [..._intervals]..sort();
    final total = sorted.reduce((sum, interval) => sum + interval);
    return {
      'type': 'measured',
      'frames': sorted.length,
      'fps': sorted.length * 1000 / total,
      'median': sorted[sorted.length ~/ 2],
      'worst': sorted.last,
      'slow': sorted.where((interval) => interval > 34).length,
    };
  }
}

Future<Map<String, Object?>> measureFrames(
  TickerProvider provider,
  Duration duration,
) async {
  final meter = FrameMeter();
  final ticker = provider.createTicker(meter.add);
  ticker.start().ignore();
  await Future<void>.delayed(duration);
  ticker.dispose();
  return meter.summarize();
}
