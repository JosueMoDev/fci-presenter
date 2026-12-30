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
const _cycles = 10;
const _maxFrameTime = Duration(milliseconds: 100);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = createPresenterContainer(
    storage: LibraryStorage.inMemory(),
  );
  await runPresenter(container);
  final check = _RealOutputsCheck(container);
  try {
    await check.run().timeout(const Duration(minutes: 2));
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
    await _pause(const Duration(seconds: 3));
    final external = _outputs.connected;
    expect('hay una pantalla externa conectada', isMet: external.isNotEmpty);
    for (final output in external) {
      await _checkOutput(output);
    }
  }

  Future<void> _checkOutput(Output output) async {
    stdout.writeln('--- ${output.name} ${output.width}×${output.height}');
    final focusBefore = FocusManager.instance.primaryFocus;

    await _toggle(output);
    final view = _openView();
    expect('la salida se abre', isMet: view != null && !_outputs.hasFailed);
    if (view == null) return;

    expect(
      'el panel conserva el teclado',
      isMet: FocusManager.instance.primaryFocus == focusBefore,
    );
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
    expect('la salida se cierra', isMet: _openView() == null);

    for (var cycle = 0; cycle < _cycles; cycle++) {
      await _toggle(output);
      await _toggle(output);
    }
    expect(
      'abre y cierra $_cycles veces más',
      isMet: _openView() == null && !_outputs.hasFailed,
    );
  }

  Future<void> _checkProjection() async {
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
        isMet:
            _openView()?.widget.state == _container.read(projectionProvider) &&
            watch.elapsed < _maxFrameTime,
      );
      await _pause(const Duration(milliseconds: 700));
    }
  }

  Future<void> _toggle(Output output) async {
    await _container.read(outputsProvider.notifier).toggle(output);
    await _pause(const Duration(milliseconds: 300));
  }

  Future<void> _pause(Duration duration) => Future<void>.delayed(duration);

  _OutputElement? _openView() {
    _OutputElement? found;
    void visit(Element element, {required bool isInOutput}) {
      final widget = element.widget;
      if (isInOutput && widget is OutputView) {
        found = _OutputElement(element, widget);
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
