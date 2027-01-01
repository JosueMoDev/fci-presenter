import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/run_presenter.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/output/output_view.dart';

const _song = Song(
  id: 'check',
  title: 'Comprobación',
  lyrics: 'Primera línea\n\nSegunda línea',
);
const _cycles = 50;
const _cyclesPerReport = 10;
const int _bytesPerMegabyte = 1024 * 1024;
const _maxSearchTime = Duration(seconds: 30);
const _maxCloseTime = Duration(seconds: 2);
const _maxFrameTime = Duration(milliseconds: 100);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = createPresenterContainer(
    storage: LibraryStorage.inMemory(),
  );
  await runPresenter(container);
  final check = _RealOutputsCheck(container);
  try {
    await check.run().timeout(const Duration(minutes: 6));
  } on Object catch (error) {
    check.expect('la prueba termina sin errores ($error)', isMet: false);
  }
  stdout.writeln(check.hasFailed ? 'RESULTADO: FALLO' : 'RESULTADO: OK');
  await stdout.flush();
  exit(check.hasFailed ? 1 : 0);
}

class _RealOutputsCheck {
  new(this._container);

  final ProviderContainer _container;
  bool hasFailed = false;

  OutputsState get _outputs => _container.read(outputsProvider);

  void expect(String description, {required bool isMet}) {
    hasFailed = hasFailed || !isMet;
    stdout.writeln('${isMet ? 'OK   ' : 'FALLO'} $description');
  }

  Future<void> run() async {
    final external = await _waitForOutputs();
    stdout.writeln('Pantallas externas: ${external.length}');
    expect('hay una pantalla externa conectada', isMet: external.isNotEmpty);
    for (final output in external) {
      await _checkOutput(output);
    }
    if (external.length > 1) await _checkTogether(external);
  }

  Future<List<Output>> _waitForOutputs() async {
    final subscription = _container.listen(outputsProvider, (_, _) {});
    stdout.writeln('Buscando pantallas externas…');
    final watch = Stopwatch()..start();
    while (_outputs.connected.isEmpty && watch.elapsed < _maxSearchTime) {
      await _pause(const Duration(milliseconds: 500));
    }
    await _pause(const Duration(seconds: 3));
    subscription.close();
    return _outputs.connected;
  }

  Future<void> _checkOutput(Output output) async {
    stdout.writeln(
      '--- ${output.name} ${output.width}×${output.height} '
      '| marca: ${output.brand ?? 'desconocida'} '
      '| conexión: ${output.connection?.name ?? 'desconocida'} '
      '| dispositivo: ${output.device.name}',
    );
    final focusBefore = FocusManager.instance.primaryFocus;

    await _toggle(output);
    final view = _openView();
    expect('la salida se abre', isMet: view != null && !_outputs.hasFailed);
    if (view == null) return;

    final focusAfter = FocusManager.instance.primaryFocus;
    final wasActive = focusBefore != FocusManager.instance.rootScope;
    final keepsKeyboard = wasActive
        ? focusAfter == focusBefore
        : _isInOperatorPanel(focusAfter, outputView: view.element);
    expect(
      'el panel conserva el teclado '
      '(app al frente: ${wasActive ? 'sí' : 'no'})',
      isMet: keepsKeyboard,
    );
    if (!keepsKeyboard) {
      stdout
        ..writeln('      antes: ${_describeFocus(focusBefore)}')
        ..writeln('      después: ${_describeFocus(focusAfter)}');
    }
    if (!output.hasOperator) {
      final size = View.of(view.element).physicalSize;
      expect(
        'cubre la pantalla completa '
        '(${size.width.round()}×${size.height.round()})',
        isMet:
            size.width.round() == output.width &&
            size.height.round() == output.height,
      );
    }
    await _checkProjection();

    await _toggle(output);
    await _expectOpenCount('la salida se cierra', 0);

    var failures = 0;
    for (var cycle = 1; cycle <= _cycles; cycle++) {
      await _toggle(output);
      if (_outputs.hasFailed) failures++;
      await _toggle(output);
      if (_outputs.hasFailed) failures++;
      if (cycle % _cyclesPerReport == 0) {
        final memory = ProcessInfo.currentRss ~/ _bytesPerMegabyte;
        stdout.writeln('      ciclo $cycle de $_cycles · $memory MB');
      }
    }
    expect(
      'abre y cierra $_cycles veces más ($failures errores)',
      isMet: failures == 0,
    );
    await _expectOpenCount('no queda ninguna salida abierta', 0);
  }

  Future<void> _checkTogether(List<Output> outputs) async {
    stdout.writeln('--- ${outputs.length} pantallas a la vez');
    for (final output in outputs) {
      await _toggle(output);
    }
    expect(
      'todas las salidas se abren',
      isMet: _openViews().length == outputs.length && !_outputs.hasFailed,
    );
    await _checkProjection(openCount: outputs.length);

    await _toggle(outputs.first);
    await _expectOpenCount('se cierra solo una', outputs.length - 1);
    expect(
      'al cerrar una, las demás siguen con lo que está en vivo',
      isMet: _showsLive(outputs.length - 1),
    );
    for (final output in outputs.skip(1)) {
      await _toggle(output);
    }
    await _expectOpenCount('todas las salidas se cierran', 0);
  }

  Future<void> _expectOpenCount(String description, int count) async {
    final watch = Stopwatch()..start();
    while (_openViews().length != count && watch.elapsed < _maxCloseTime) {
      await _pause(const Duration(milliseconds: 50));
    }
    final open = _openViews().length;
    final views = WidgetsBinding.instance.platformDispatcher.views.length;
    expect(
      '$description (espera extra: ${watch.elapsedMilliseconds} ms, '
      'salidas: $open, vistas del motor: $views)',
      isMet: open == count,
    );
  }

  bool _isInOperatorPanel(FocusNode? node, {required Element outputView}) {
    final context = node?.context;
    if (context == null) return false;
    final viewId = View.maybeOf(context)?.viewId;
    return viewId != null && viewId != View.of(outputView).viewId;
  }

  String _describeFocus(FocusNode? node) {
    final context = node?.context;
    final isInOutput =
        context?.findAncestorWidgetOfExactType<LiveOutput>() != null;
    final viewId = context == null ? null : View.maybeOf(context)?.viewId;
    return '${node?.debugLabel ?? node.runtimeType} '
        '| vista: $viewId | en una salida: $isInOutput';
  }

  bool _showsLive(int openCount) {
    final live = _container.read(projectionProvider);
    final views = _openViews();
    return views.length == openCount &&
        views.every((view) => view.widget.state == live);
  }

  Future<void> _checkProjection({int openCount = 1}) async {
    final projection = _container.read(projectionProvider.notifier);
    final content = _song.toProjectable();
    final actions = <String, VoidCallback>{
      'muestra la línea elegida': () =>
          projection.project(content, content.fragments.first),
      'avanza a la siguiente': projection.next,
      'oculta el texto': () => projection.toggleMode(ProjectionMode.textHidden),
      'recupera el texto': () =>
          projection.toggleMode(ProjectionMode.textHidden),
    };
    for (final MapEntry(key: description, value: act) in actions.entries) {
      final watch = Stopwatch()..start();
      act();
      await SchedulerBinding.instance.endOfFrame;
      watch.stop();
      expect(
        '$description en ${watch.elapsedMilliseconds} ms',
        isMet: _showsLive(openCount) && watch.elapsed < _maxFrameTime,
      );
      await _pause(const Duration(milliseconds: 700));
    }
  }

  Future<void> _toggle(Output output) async {
    await _container.read(outputsProvider.notifier).toggle(output);
    await _pause(const Duration(milliseconds: 300));
  }

  Future<void> _pause(Duration duration) => Future<void>.delayed(duration);

  _OutputElement? _openView() => _openViews().firstOrNull;

  List<_OutputElement> _openViews() {
    final found = <_OutputElement>[];
    void visit(Element element, {required bool isInOutput}) {
      final widget = element.widget;
      if (isInOutput && widget is OutputView) {
        found.add(_OutputElement(element, widget));
        return;
      }
      element.visitChildren(
        (child) => visit(child, isInOutput: isInOutput || widget is LiveOutput),
      );
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root != null) visit(root, isInOutput: false);
    return found;
  }
}

class _OutputElement {
  const new(this.element, this.widget);

  final Element element;
  final OutputView widget;
}
