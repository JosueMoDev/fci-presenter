import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/run_presenter.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/startup/startup_screen.dart';

const _cycles = 5;
const _maxSearchTime = Duration(seconds: 30);
const _maxChangeTime = Duration(seconds: 6);
const _timeToLook = Duration(seconds: 3);
const _windowsPlugin = MethodChannel('multiview_desktop');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = createPresenterContainer(
    storage: LibraryStorage.inMemory(),
  );
  await runPresenter(container);
  final check = _ClosingOutputsCheck(container);
  try {
    await check.run().timeout(const Duration(minutes: 3));
  } on Object catch (error) {
    check.expect('la prueba termina sin errores ($error)', isMet: false);
  }
  stdout.writeln(check.hasFailed ? 'RESULTADO: FALLO' : 'RESULTADO: OK');
  await stdout.flush();
  await check.closeOperatorWindow();
}

class _ClosingOutputsCheck {
  new(this._container);

  final ProviderContainer _container;
  final Set<int> _knownWindows = {};
  bool hasFailed = false;

  OutputsState get _outputs => _container.read(outputsProvider);

  void expect(String description, {required bool isMet}) {
    hasFailed = hasFailed || !isMet;
    stdout.writeln('${isMet ? 'OK   ' : 'FALLO'} $description');
  }

  Future<void> run() async {
    _container.listen(outputsProvider, (_, _) {});
    stdout.writeln('Buscando pantallas externas…');
    await _waitUntil(() => _outputs.connected.isNotEmpty, _maxSearchTime);
    await _pause(_timeToLook);
    final external = _outputs.connected;
    expect(
      'hay pantallas externas: ${external.map((o) => o.name).join(', ')}',
      isMet: external.isNotEmpty,
    );
    if (external.isEmpty) return;

    _show('Paso 1\nTodas las pantallas se abren a la vez');
    await _toggleAll(external);
    await _expectOpen('todas se abren a la vez', external.length);
    await _pause(_timeToLook);

    _show('Paso 2\nSe cierran y se abren juntas $_cycles veces');
    await _pause(_timeToLook);
    for (var cycle = 1; cycle <= _cycles; cycle++) {
      await _toggleAll(external);
      await _expectOpen('vuelta $cycle: todas cerradas', 0);
      await _toggleAll(external);
      await _expectOpen('vuelta $cycle: todas abiertas', external.length);
    }

    _show('Paso 3\nLa app se reinicia: estas ventanas deben cerrarse');
    await _pause(_timeToLook);
    _container.invalidate(displayGatewayProvider);
    await _waitUntil(
      () => _outputs.connected.length == external.length,
      _maxChangeTime,
    );
    await _expectOpen('tras el reinicio no queda ninguna ventana', 0);
    expect(
      'todas las tarjetas dicen «Sin proyectar»',
      isMet: _outputs.openIds.isEmpty && _outputs.busyIds.isEmpty,
    );
    await _pause(_timeToLook);

    _show('Paso 4\nProyectar funciona a la primera después del reinicio');
    await _toggleAll(external);
    await _expectOpen('todas proyectan a la primera', external.length);
    await _pause(_timeToLook);
    await _toggleAll(external);
    await _expectOpen('todas dejan de proyectar a la primera', 0);

    _show('Paso 5\nSe cierra la app: todo debe desaparecer');
    await _toggleAll(external);
    await _expectOpen('todas abiertas antes de cerrar la app', external.length);
    await _pause(_timeToLook);
  }

  Future<void> closeOperatorWindow() async {
    final operatorView = _viewsWith<StartupScreen>().single;
    if (!await _isVisible(operatorView)) {
      stdout.writeln(
        'RESULTADO: FALLO, no se encontró la ventana del operador',
      );
      await stdout.flush();
      exit(1);
    }
    stdout.writeln(
      'ÚLTIMO PASO: se cierra solo la ventana del operador. '
      'La app y todas las pantallas deben cerrarse solas.',
    );
    await stdout.flush();
    unawaited(
      _windowsPlugin.invokeMethod<void>('destroyWindow', {
        'viewId': operatorView,
      }),
    );
    await _pause(_maxChangeTime);
    stdout.writeln('RESULTADO: FALLO, la app sigue abierta');
    await stdout.flush();
    exit(1);
  }

  void _show(String text) {
    stdout.writeln('--- ${text.replaceAll('\n', ': ')}');
    final content = Song(
      id: 'check',
      title: 'Comprobación',
      lyrics: text,
    ).toProjectable();
    _container
        .read(projectionProvider.notifier)
        .project(content, content.fragments.first);
  }

  Future<void> _toggleAll(List<Output> outputs) => Future.wait([
    for (final output in outputs)
      _container.read(outputsProvider.notifier).toggle(output),
  ]);

  Future<void> _expectOpen(String description, int count) async {
    final watch = Stopwatch()..start();
    var open = await _countVisible();
    while (open != count && watch.elapsed < _maxChangeTime) {
      await _pause(const Duration(milliseconds: 50));
      open = await _countVisible();
    }
    expect(
      '$description (ventanas visibles: $open, '
      'contenidos en Flutter: ${_viewsWith<LiveOutput>().length}, '
      '${watch.elapsedMilliseconds} ms)',
      isMet: open == count && !_outputs.hasFailed,
    );
  }

  Future<int> _countVisible() async {
    _knownWindows.addAll(_viewsWith<LiveOutput>());
    var count = 0;
    for (final viewId in _knownWindows) {
      if (await _isVisible(viewId)) count++;
    }
    return count;
  }

  Future<bool> _isVisible(int viewId) async {
    try {
      return await _windowsPlugin.invokeMethod<bool>('isVisible', {
            'viewId': viewId,
          }) ??
          false;
    } on PlatformException catch (error) {
      if (error.code == 'NO_WINDOW') return false;
      rethrow;
    }
  }

  Set<int> _viewsWith<T extends Widget>() {
    final viewIds = <int>{};
    void visit(Element element) {
      if (element.widget is T) {
        viewIds.add(View.of(element).viewId);
      } else {
        element.visitChildren(visit);
      }
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    return viewIds;
  }

  Future<void> _waitUntil(bool Function() isMet, Duration limit) async {
    final watch = Stopwatch()..start();
    while (!isMet() && watch.elapsed < limit) {
      await _pause(const Duration(milliseconds: 50));
    }
  }

  Future<void> _pause(Duration duration) => Future<void>.delayed(duration);
}
