import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/run_presenter.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/load_passage.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/startup/startup_notifier.dart';
import 'package:presenter/output/animations/animation_style.dart';
import 'package:presenter/output/output_animation.dart';
import 'package:presenter/output/output_view.dart';

const _bookId = 'JHN';
const _chapter = 3;
const _firstVerse = 16;
const _lastVerse = 18;
const int _bytesPerMegabyte = 1024 * 1024;
const _maxStartTime = Duration(seconds: 60);
const _maxSearchTime = Duration(seconds: 30);
const _maxChangeTime = Duration(seconds: 6);
const _timeToLook = Duration(seconds: 3);
const _timeToSettle = Duration(milliseconds: 1500);
const _samplesPerAnimation = 4;
const _timeBetweenSamples = Duration(seconds: 1);
const _maxFrameWork = Duration(microseconds: 16667);
const _maxSlowShare = 0.05;
const _minFramesPerSecond = 24;
const _maxMemoryGrowth = 30;
const _maxFramesAtRest = 20;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = createPresenterContainer(
    storage: LibraryStorage.inMemory(),
  );
  await runPresenter(container);
  final check = _ServiceCheck(container);
  try {
    await check.run().timeout(const Duration(minutes: 4));
  } on Object catch (error) {
    check.expect('la prueba termina sin errores ($error)', isMet: false);
  }
  stdout.writeln(check.hasFailed ? 'RESULTADO: FALLO' : 'RESULTADO: OK');
  await stdout.flush();
  exit(check.hasFailed ? 1 : 0);
}

class _ServiceCheck {
  new(this._container);

  final ProviderContainer _container;
  final List<FrameTiming> _frames = [];
  bool hasFailed = false;

  OutputsState get _outputs => _container.read(outputsProvider);

  ProjectionState get _live => _container.read(projectionProvider);

  ProjectionNotifier get _projection =>
      _container.read(projectionProvider.notifier);

  int? get _liveVerse => switch (_live.liveFragment) {
    final fragment? => BibleChapter.verseOf(fragment),
    null => null,
  };

  void expect(String description, {required bool isMet}) {
    hasFailed = hasFailed || !isMet;
    stdout.writeln('${isMet ? 'OK   ' : 'FALLO'} $description');
  }

  Future<void> run() async {
    _container.listen(outputsProvider, (_, _) {});
    stdout.writeln('Abriendo la app y buscando pantallas externas…');
    await _waitUntil(
      () => _container.read(startupProvider).isFinished,
      _maxStartTime,
    );
    await _waitUntil(() => _outputs.connected.isNotEmpty, _maxSearchTime);
    await _pause(_timeToLook);
    final external = _outputs.connected;
    expect(
      'hay pantallas externas: ${external.map((o) => o.name).join(', ')}',
      isMet: external.isNotEmpty,
    );
    if (external.isEmpty) return;

    await _checkWelcome(external);
    await _checkRange(external.length);
    await _checkAnimations(external.length);
    await _checkClear(external);
  }

  Future<void> _checkWelcome(List<Output> external) async {
    _announce('Paso 1: la bienvenida aparece al pulsar Proyectar');
    expect('ninguna pantalla se abre sola', isMet: _countOutputs() == 0);
    await _toggleAll(external);
    await _waitUntil(() => _countOutputs() == external.length, _maxChangeTime);
    expect(
      'la bienvenida está en ${_countOutputs()} de ${external.length}',
      isMet:
          _live.liveContent?.origin == welcomeOrigin &&
          _showsLive(external.length),
    );
    await _pause(_timeToLook);
  }

  Future<void> _checkRange(int openCount) async {
    _announce('Paso 2: se proyecta Juan 3:$_firstVerse-$_lastVerse');
    final passage = VerseId.ofVerses(
      versionId: BibleVersion.defaultId,
      bookId: _bookId,
      chapter: _chapter,
      verses: [for (var v = _firstVerse; v <= _lastVerse; v++) v],
    );
    final content = passage == null ? null : await _load(passage);
    final first = content?.fragments.firstOrNull;
    expect('el arreglo se carga', isMet: first != null);
    if (passage == null || content == null || first == null) return;

    await _container.read(servicePlanProvider.notifier).useAsReading(content);
    _projection.project(content, first);
    final bible = _container.read(bibleProvider.notifier);
    await bible.openVerse(passage);
    await _expectVerse('empieza en el primero', _firstVerse, openCount);
    for (var verse = _firstVerse + 1; verse <= _lastVerse; verse++) {
      _projection.next();
      await _expectVerse('avanza', verse, openCount);
    }
    _projection.next();
    await _expectVerse('no sale del arreglo', _lastVerse, openCount);

    _announce('Paso 3: se desbloquea el arreglo');
    final before = _live.liveFragment;
    expect('se desbloquea', isMet: bible.releaseRange());
    await _expectVerse('no cambia lo que está en vivo', _lastVerse, openCount);
    expect('el texto es el mismo', isMet: _live.liveFragment == before);
    _projection.next();
    await _expectVerse('ya pasa al siguiente', _lastVerse + 1, openCount);
  }

  Future<ProjectableContent?> _load(VerseId passage) async =>
      switch (await loadPassage(
        _container.read(bibleSourceProvider),
        passage,
      )) {
        Success(:final value) => value,
        Failure() => null,
      };

  Future<void> _expectVerse(String description, int verse, int count) async {
    await _pause(_timeToSettle);
    expect(
      '$description (versículo $_liveVerse)',
      isMet: _liveVerse == verse && _showsLive(count),
    );
  }

  Future<void> _checkAnimations(int openCount) async {
    _announce('Paso 4: las animaciones, una por una. Mira si se mueven fluido');
    final live = _live;
    final animations = _container.read(animationSwitchProvider.notifier);
    final memory = <int>[];
    for (final animation in OccasionAnimation.values) {
      await animations.show(animation);
      await _pause(_timeToSettle);
      expect(
        '${animation.label}: está en todas y no cambia lo que está en vivo',
        isMet:
            _countInOutputs<OutputAnimation>() == openCount &&
            _live == live &&
            _showsLive(openCount),
      );
      _expectSmooth(
        await _recordFrames(() async {
          for (var sample = 0; sample < _samplesPerAnimation; sample++) {
            await _pause(_timeBetweenSamples);
            memory.add(ProcessInfo.currentRss ~/ _bytesPerMegabyte);
          }
        }),
      );
    }
    _expectStable(memory);
  }

  void _expectSmooth(List<FrameTiming> frames) {
    if (frames.length < 2) {
      expect('se miden los cuadros', isMet: false);
      return;
    }
    final starts = [
      for (final frame in frames)
        frame.timestampInMicroseconds(FramePhase.buildStart),
    ];
    final seconds =
        (starts.last - starts.first) / Duration.microsecondsPerSecond;
    final rate = (frames.length - 1) / seconds;
    expect(
      'fluidez: ${rate.toStringAsFixed(0)} cuadros por segundo',
      isMet: rate >= _minFramesPerSecond,
    );
    final slow = frames.where(
      (frame) =>
          frame.buildDuration > _maxFrameWork ||
          frame.rasterDuration > _maxFrameWork,
    );
    final share = slow.length / frames.length;
    final longest = frames
        .expand((frame) => [frame.buildDuration, frame.rasterDuration])
        .map((work) => work.inMicroseconds)
        .reduce(max);
    expect(
      'cuadros lentos: ${slow.length} de ${frames.length} '
      '(${(share * 100).toStringAsFixed(1)} %), '
      'el peor ${(longest / 1000).toStringAsFixed(1)} ms',
      isMet: share <= _maxSlowShare,
    );
  }

  void _expectStable(List<int> memory) {
    final part = memory.length ~/ 3;
    final growth =
        memory.skip(memory.length - part).reduce(min) -
        memory.take(part).reduce(min);
    expect(
      'memoria: de ${memory.first} a ${memory.last} MB, crece $growth MB',
      isMet: growth <= _maxMemoryGrowth,
    );
  }

  Future<void> _checkClear(List<Output> external) async {
    _announce('Paso 5: al quitar la animación, la app descansa');
    _container.read(animationSwitchProvider.notifier).turnOff();
    _projection.clear();
    await _pause(_timeToSettle);
    expect(
      'no queda ninguna animación',
      isMet: _find<OutputAnimation>(everywhere: true).isEmpty,
    );
    final frames = await _recordFrames(() => _pause(_timeToLook));
    expect(
      'la app descansa (${frames.length} cuadros en '
      '${_timeToLook.inSeconds} s)',
      isMet: frames.length <= _maxFramesAtRest,
    );
    await _toggleAll(external);
    await _waitUntil(() => _countOutputs() == 0, _maxChangeTime);
    expect('todas las pantallas se cierran', isMet: _countOutputs() == 0);
  }

  Future<List<FrameTiming>> _recordFrames(
    Future<void> Function() action,
  ) async {
    await _pause(_timeToSettle);
    _frames.clear();
    SchedulerBinding.instance.addTimingsCallback(_frames.addAll);
    await action();
    await _pause(_timeToSettle);
    SchedulerBinding.instance.removeTimingsCallback(_frames.addAll);
    return List.of(_frames);
  }

  void _announce(String text) => stdout.writeln('--- $text');

  Future<void> _toggleAll(List<Output> outputs) => Future.wait([
    for (final output in outputs)
      _container.read(outputsProvider.notifier).toggle(output),
  ]);

  int _countOutputs() => _countInOutputs<OutputView>();

  int _countInOutputs<T extends Widget>() => _find<T>().length;

  bool _showsLive(int openCount) {
    final views = _find<OutputView>();
    return !_outputs.hasFailed &&
        views.length == openCount &&
        views.every((view) => view.state == _live);
  }

  List<T> _find<T extends Widget>({bool everywhere = false}) {
    final found = <T>[];
    void visit(Element element, {required bool isInOutput}) {
      final widget = element.widget;
      if (isInOutput && widget is T) {
        found.add(widget);
        return;
      }
      element.visitChildren(
        (child) => visit(child, isInOutput: isInOutput || widget is LiveOutput),
      );
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root != null) visit(root, isInOutput: everywhere);
    return found;
  }

  Future<void> _waitUntil(bool Function() isMet, Duration limit) async {
    final watch = Stopwatch()..start();
    while (!isMet() && watch.elapsed < limit) {
      await _pause(const Duration(milliseconds: 50));
    }
  }

  Future<void> _pause(Duration duration) => Future<void>.delayed(duration);
}
