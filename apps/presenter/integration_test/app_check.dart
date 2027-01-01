import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' show LiveWidgetController;
import 'package:infrastructure/infrastructure.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/run_presenter.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/startup/startup_notifier.dart';
import 'package:presenter/output/output_view.dart';

import 'app_tour.dart';

const _cycles = int.fromEnvironment('CYCLES', defaultValue: 3);
const int _bytesPerMegabyte = 1024 * 1024;
const _maxMemoryGrowth = 60;
const _maxStartTime = Duration(seconds: 60);
const _timeToFindOutputs = Duration(seconds: 4);
const _maxCycleTime = Duration(minutes: 5);
const _memorySamples = 5;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = createPresenterContainer(
    storage: LibraryStorage.inMemory(),
  );
  await container.read(songRepositoryProvider).save(tourSong);
  await runPresenter(container);
  final check = _AppCheck(container)..listenToErrors();
  try {
    await check.run();
  } on Object catch (error) {
    check.report('la prueba termina sin detenerse ($error)', isMet: false);
  }
  stdout.writeln(
    check.failures == 0
        ? 'RESULTADO: OK'
        : 'RESULTADO: FALLO (${check.failures})',
  );
  await stdout.flush();
  exit(check.failures == 0 ? 0 : 1);
}

class _AppCheck {
  new(this._container);

  final ProviderContainer _container;
  int failures = 0;
  int _errors = 0;

  void listenToErrors() {
    final report = FlutterError.onError;
    FlutterError.onError = (details) {
      _errors++;
      stdout.writeln('ERROR ${details.exceptionAsString().split('\n').first}');
      report?.call(details);
    };
    PlatformDispatcher.instance.onError = (error, _) {
      _errors++;
      stdout.writeln('ERROR $error');
      return true;
    };
  }

  void report(String description, {required bool isMet}) {
    if (!isMet) failures++;
    stdout.writeln('${isMet ? 'OK   ' : 'FALLO'} $description');
  }

  Future<void> run() async {
    _container.listen(outputsProvider, (_, _) {});
    final watch = Stopwatch()..start();
    while (!_container.read(startupProvider).isFinished &&
        watch.elapsed < _maxStartTime) {
      await _pause(const Duration(milliseconds: 100));
    }
    await _pause(_timeToFindOutputs);
    await _openOutputs();
    final memory = <int>[];
    for (var cycle = 1; cycle <= _cycles; cycle++) {
      stdout.writeln('--- Ciclo $cycle de $_cycles');
      final errorsBefore = _errors;
      await AppTour(
        container: _container,
        hands: LiveWidgetController(WidgetsBinding.instance),
        pause: _pause,
        report: report,
        isShownOutside: _isShownOutside,
      ).run().timeout(_maxCycleTime);
      memory.add(await _memoryAtRest());
      report(
        'Ciclo $cycle: ${_errors - errorsBefore} errores, ${memory.last} MB',
        isMet: _errors == errorsBefore,
      );
    }
    if (memory.length < 2) return;
    final growth = memory.last - memory.first;
    report(
      'Memoria por ciclo: ${memory.join(', ')} MB (cambio: $growth MB)',
      isMet: growth <= _maxMemoryGrowth,
    );
  }

  Future<void> _openOutputs() async {
    final outputs = _container.read(outputsProvider).connected;
    stdout.writeln(
      outputs.isEmpty
          ? 'Sin TV conectada: se revisa en el panel.'
          : 'Pantallas: ${outputs.map((output) => output.name).join(', ')}',
    );
    for (final output in outputs) {
      await _container.read(outputsProvider.notifier).toggle(output);
    }
    await _pause(_timeToFindOutputs);
    if (outputs.isEmpty) return;
    report(
      'Las pantallas se abren',
      isMet:
          _shownStates().length == outputs.length &&
          !_container.read(outputsProvider).hasFailed,
    );
  }

  bool _isShownOutside() {
    final live = _container.read(projectionProvider);
    final states = _shownStates();
    return states.length == _container.read(outputsProvider).openIds.length &&
        states.every((state) => state == live);
  }

  List<Object> _shownStates() {
    final states = <Object>[];
    void visit(Element element, {required bool isOutside}) {
      final widget = element.widget;
      if (isOutside && widget is OutputView) {
        states.add(widget.state);
        return;
      }
      element.visitChildren(
        (child) => visit(child, isOutside: isOutside || widget is LiveOutput),
      );
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root != null) visit(root, isOutside: false);
    return states;
  }

  Future<int> _memoryAtRest() async {
    final samples = <int>[];
    for (var sample = 0; sample < _memorySamples; sample++) {
      await _pause(const Duration(milliseconds: 500));
      samples.add(ProcessInfo.currentRss ~/ _bytesPerMegabyte);
    }
    return samples.reduce(min);
  }

  Future<void> _pause(Duration duration) => Future<void>.delayed(duration);
}
