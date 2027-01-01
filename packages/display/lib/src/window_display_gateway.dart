import 'dart:async';

import 'package:core/core.dart';
import 'package:display/src/operator_focus.dart';
import 'package:display/src/output_json.dart';
import 'package:display/src/output_window.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class WindowDisplayGateway implements DisplayGateway {
  new({required this._buildOutput, this._openWindow = openOutputWindow}) {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  static const _channel = MethodChannel('display/outputs');
  static const _maxWait = Duration(seconds: 5);

  final Widget Function(String outputId) _buildOutput;
  final OutputWindowOpener _openWindow;
  final Map<String, OutputWindow> _windows = {};

  late final StreamController<List<Output>> _outputs = StreamController(
    onListen: () => unawaited(_loadOutputs()),
  );

  @override
  Stream<List<Output>> get outputs => _outputs.stream;

  @override
  Future<bool> open(String outputId) async {
    if (_windows.containsKey(outputId)) return true;
    final focusToRestore = operatorFocus();
    var isAbandoned = false;

    final hasOpened = await _succeeds(() async {
      final window = await _openWindow(() => _buildOutput(outputId));
      if (isAbandoned) {
        await _discard(window);
        return;
      }
      _windows[outputId] = window;
      await _channel.invokeMethod<void>('present', {
        'viewId': window.viewId,
        'displayId': outputId,
      });
      await SchedulerBinding.instance.endOfFrame;
    });

    if (hasOpened) {
      focusToRestore?.requestFocus();
    } else {
      isAbandoned = true;
      final window = _windows.remove(outputId);
      if (window != null) unawaited(_discard(window));
    }
    return hasOpened;
  }

  @override
  Future<bool> close(String outputId) async {
    final window = _windows.remove(outputId);
    return window == null || await _discard(window);
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_outputs.close());
  }

  Future<bool> _discard(OutputWindow window) async {
    final hasClosed = await _succeeds(() async {
      await _channel.invokeMethod<void>('forget', {'viewId': window.viewId});
      await window.close();
    });
    if (!hasClosed) {
      unawaited(
        _succeeds(
          () =>
              _channel.invokeMethod<void>('destroy', {'viewId': window.viewId}),
        ),
      );
    }
    return hasClosed;
  }

  Future<void> _loadOutputs() async {
    await _succeeds(() => _channel.invokeMethod<void>('reset'));
    try {
      _publish(await _channel.invokeMethod<Object?>('displays'));
    } on Exception {
      _publish(null);
    }
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (call.method == 'displaysChanged') _publish(call.arguments);
  }

  void _publish(Object? json) {
    if (!_outputs.isClosed) _outputs.add(externalOutputsFromJson(json));
  }

  Future<bool> _succeeds(Future<void> Function() action) async {
    try {
      await action().timeout(_maxWait);
      return true;
    } on Object {
      return false;
    }
  }
}
