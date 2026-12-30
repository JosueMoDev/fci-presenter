import 'dart:async';

import 'package:core/core.dart';
import 'package:display/src/operator_focus.dart';
import 'package:display/src/output_json.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

class WindowDisplayGateway implements DisplayGateway {
  new({required this._buildOutput}) {
    _channel.setMethodCallHandler(_onNativeCall);
  }

  static const _channel = MethodChannel('display/outputs');
  static const _openTimeout = Duration(seconds: 5);

  final Widget Function(String outputId) _buildOutput;
  final Map<String, int> _windowIds = {};

  late final StreamController<List<Output>> _outputs = StreamController(
    onListen: () => unawaited(_loadOutputs()),
  );

  @override
  Stream<List<Output>> get outputs => _outputs.stream;

  @override
  Future<bool> open(String outputId) => _succeeds(() async {
    if (_windowIds.containsKey(outputId)) return;
    final focusToRestore = operatorFocus();
    final windowId = await _createWindow(outputId);
    _windowIds[outputId] = windowId;
    try {
      await _channel.invokeMethod<void>('present', {
        'viewId': MultiViewDesktop.fromId(windowId).internalViewId,
        'displayId': outputId,
      });
    } on Object {
      await _closeWindow(outputId);
      rethrow;
    }
    await SchedulerBinding.instance.endOfFrame;
    focusToRestore?.requestFocus();
  });

  @override
  Future<bool> close(String outputId) =>
      _succeeds(() => _closeWindow(outputId));

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_outputs.close());
  }

  Future<int> _createWindow(String outputId) async {
    final created = Completer<int>();
    unawaited(
      openWindow(
        (_, windowId) {
          if (!created.isCompleted) created.complete(windowId);
          return _buildOutput(outputId);
        },
        options: const WindowOptions(
          title: 'Salida',
          showOnInit: false,
          backgroundColor: Color(0xFF000000),
        ),
      ).then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          if (!created.isCompleted) created.completeError(error, stackTrace);
        },
      ),
    );
    final windowId = await created.future.timeout(_openTimeout);
    await SchedulerBinding.instance.endOfFrame;
    return windowId;
  }

  Future<void> _closeWindow(String outputId) async {
    final windowId = _windowIds.remove(outputId);
    if (windowId == null) return;
    final window = MultiViewDesktop.fromId(windowId);
    await _channel.invokeMethod<void>('forget', {
      'viewId': window.internalViewId,
    });
    await window.closeWindow();
  }

  Future<void> _loadOutputs() async {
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
      await action();
      return true;
    } on Exception {
      return false;
    }
  }
}
