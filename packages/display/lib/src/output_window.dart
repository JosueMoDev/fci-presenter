import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

abstract interface class OutputWindow {
  int get viewId;

  Future<void> close();
}

typedef OutputWindowOpener = Future<OutputWindow> Function(
  ValueGetter<Widget> buildContent,
);

Future<OutputWindow> openOutputWindow(ValueGetter<Widget> buildContent) async {
  final created = Completer<int>();
  unawaited(
    openWindow(
      (_, windowId) {
        if (!created.isCompleted) created.complete(windowId);
        return buildContent();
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
  final windowId = await created.future;
  await SchedulerBinding.instance.endOfFrame;
  return _PluginWindow(MultiViewDesktop.fromId(windowId));
}

class _PluginWindow implements OutputWindow {
  const new(this._window);

  final MultiViewDesktop _window;

  @override
  int get viewId => _window.internalViewId;

  @override
  Future<void> close() => _window.closeWindow();
}
