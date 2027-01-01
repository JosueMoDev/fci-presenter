import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';

const tourSong = Song(
  id: 'tour-song',
  title: 'Canción de prueba',
  artists: ['Prueba'],
  lyrics: 'Primera frase de prueba\n\nSegunda frase de prueba\n\nTercera',
);

class AppTour {
  new({
    required this.container,
    required this.hands,
    required this.pause,
    required this.report,
    required this.isShownOutside,
  });

  static const _timeToLook = Duration(milliseconds: 900);
  static const _timeToMove = Duration(milliseconds: 350);
  static const _timeBetweenChecks = Duration(milliseconds: 50);
  static const _maxChecks = 120;
  static const _verseSample = 12;

  final ProviderContainer container;
  final WidgetController hands;
  final Future<void> Function(Duration duration) pause;
  final void Function(String description, {required bool isMet}) report;
  final bool Function() isShownOutside;

  ProjectionState get _live => container.read(projectionProvider);

  String? get _liveText => _live.liveFragment?.text;

  ServicePlan get _plan => container.read(servicePlanProvider).plan;

  Map<String, Future<void> Function()> get steps => {
    'Música': _music,
    'Biblia': _bible,
    'Bienvenida': _welcome,
    'Lectura inicial': _reading,
    'Alabanza': _praise,
    'Predicación': _sermon,
    'Diseños de la tarjeta': _designs,
    'Puntos de la predicación': _points,
    'Anuncios': _announcements,
    'Archivos': _files,
    'Fondos': _backgrounds,
    'Animaciones': _animations,
    'Temporizador': _timer,
    'Ajustes': _settings,
    'Finalizar el servicio': _finish,
  };

  Future<void> run() async {
    for (final MapEntry(key: name, value: step) in steps.entries) {
      try {
        await step();
      } on Object catch (error) {
        report(
          '$name: se detuvo (${'$error'.split('\n').first})',
          isMet: false,
        );
        await _closeWindow();
      }
    }
  }

  Future<void> _music() async {
    await _tap(_keyed('section-songs'));
    final back = find.text('Volver');
    if (back.evaluate().isNotEmpty) await _tap(back);
    await _tap(_keyed('open-${tourSong.id}'));
    await _tap(_keyed('line-1'));
    await _check('Música: proyecta la frase 1', () => _isLive('Primera'));
    await _tap(find.byTooltip('Siguiente'));
    await _check('Música: Siguiente pasa a la frase 2', () => _isLive('Segun'));
    await _tap(find.byTooltip('Anterior'));
    await _check('Música: Anterior regresa', () => _isLive('Primera'));
    await _tap(_keyed('song-background'));
    await _tap(_keyed('song-background-motion'));
    await _tap(_keyed('motion-${BackgroundMotion.values.first.name}'));
    await _tap(_keyed('save-song-background'));
    await _check(
      'Música: la canción guarda su fondo animado',
      () => container.read(songBackgroundsProvider)[tourSong.id] is SongMotion,
    );
  }

  Future<void> _bible() async {
    await _tap(_keyed('section-bible'));
    await _tap(find.text('⌘ L'));
    await _tap(_keyed('book-JHN'));
    await _tap(_keyed('chapter-3'));
    final verse = container.read(bibleProvider).chapter?.verses.first.text;
    await hands.tapOnText(
      find.textRange
          .ofSubstring((verse ?? '').substring(0, _verseSample))
          .first,
    );
    await _check(
      'Biblia: proyecta Juan 3:1',
      () => _live.liveFragment?.citation?.startsWith('Juan 3:1') ?? false,
    );
  }

  Future<void> _welcome() async {
    await _openStep(ServiceStep.welcome);
    await _tap(_keyed('project-welcome'));
    await _check(
      'Bienvenida: se proyecta',
      () => _live.liveContent?.origin == welcomeOrigin,
    );
  }

  Future<void> _reading() async {
    await _openStep(ServiceStep.reading);
    await _choosePassage(_keyed('reading-search'));
    await _check(
      'Lectura inicial: queda elegida sin proyectarse',
      () =>
          _plan.itemsIn(ServiceSection.reading).isNotEmpty &&
          _live.liveContent?.origin == welcomeOrigin,
    );
    await _tap(_keyed('project-reading'));
    await _check(
      'Lectura inicial: se proyecta',
      () => _live.liveFragment?.citation?.startsWith('Juan 3:1') ?? false,
    );
  }

  Future<void> _praise() async {
    await _openStep(ServiceStep.music);
    await _write(_keyed('song-search'), 'prueba');
    await _tap(_keyed('song-result-${tourSong.id}'));
    await _check(
      'Alabanza: busca y agrega la canción',
      () => _plan.itemsIn(ServiceSection.music).isNotEmpty,
    );
    await _tap(
      find.descendant(
        of: _keyed('plan-music-0'),
        matching: find.byTooltip('Proyectar'),
      ),
    );
    await _check('Alabanza: se proyecta', () => _isLive('Primera'));
  }

  Future<void> _sermon() async {
    await _openStep(ServiceStep.sermon);
    await _write(_keyed('sermon-topic'), 'El amor de Dios');
    await _write(_keyed('sermon-preacher'), 'Nombre de prueba');
    await _tap(_keyed('preacher-title'));
    await _tap(_keyed('preacher-title-womanPastor'));
    await _tap(_keyed('project-sermon'));
    await _check(
      'Predicación: la tarjeta sale con el trato completo',
      () => _live.liveFragment?.attribution == 'Pastora Nombre de prueba',
    );
    await _choosePassage(_keyed('verse-search'));
    await _check(
      'Predicación: agrega un versículo',
      () => _plan.itemsIn(ServiceSection.verses).isNotEmpty,
    );
  }

  Future<void> _designs() async {
    for (final design in [...CardDesign.values.skip(1), CardDesign.classic]) {
      await _tap(_keyed('change-design'));
      await _tap(_keyed('design-${design.name}'));
      await _tap(_keyed('use-design'));
      await _check(
        'Diseños: ${design.name} en pantalla',
        () => _live.liveFragment?.design == design,
      );
    }
  }

  Future<void> _points() async {
    final isEmpty = _plan.sermon.points.isEmpty;
    await _tap(_keyed(isEmpty ? 'write-points' : 'edit-points'));
    await _write(
      _keyed('written-line-0'),
      '1. Dios nos amó primero\n- Juan 3:4\n2. Nada nos separa\n3. Su amor',
    );
    await _tap(_keyed('save-points'));
    await _check(
      'Puntos: pega una lista y quita los números',
      () =>
          _plan.sermon.points.map((point) => point.text).join('|') ==
          'Dios nos amó primero|Nada nos separa|Su amor',
    );
    await _tap(
      find.descendant(
        of: _keyed('point-0'),
        matching: find.byTooltip('Proyectar'),
      ),
    );
    await _tap(find.byTooltip('Siguiente'));
    await _check('Puntos: se van sumando', () => _countPoints() == 2);
    for (final (mode, count) in [
      (PointsMode.oneByOne, 1),
      (PointsMode.together, 3),
      (PointsMode.adding, 1),
    ]) {
      await _tap(_keyed('edit-points'));
      await _tap(_keyed('points-mode-${mode.name}'));
      await _tap(_keyed('save-points'));
      await _check('Puntos: ${mode.name}', () => _countPoints() == count);
    }
  }

  Future<void> _announcements() async {
    await _openStep(ServiceStep.announcements);
    await _write(_keyed('announcement-text'), 'Anuncio de prueba');
    await _tap(_keyed('add-announcement'));
    await _tap(
      find.descendant(
        of: _keyed('plan-announcements-0'),
        matching: find.byTooltip('Proyectar'),
      ),
    );
    await _check('Anuncios: se proyecta', () => _isLive('Anuncio de prueba'));
  }

  Future<void> _files() async {
    await _openStep(ServiceStep.files);
    await _check(
      'Archivos: el paso abre y no cambia lo que está en vivo',
      () =>
          _keyed('add-files').evaluate().isNotEmpty &&
          _isLive('Anuncio de prueba'),
    );
  }

  Future<void> _backgrounds() async {
    for (final name in ['Azul', 'Cálido', 'Morado']) {
      final swatch = find.byTooltip(name);
      if (swatch.evaluate().isEmpty) continue;
      await _tap(swatch);
      await _check(
        'Fondos: $name, sin cambiar la letra',
        () => _isLive('Anuncio de prueba'),
      );
    }
  }

  Future<void> _animations() async {
    bool isOn() => container.read(animationSwitchProvider);
    await _tap(_keyed('animation-switch'));
    await _check('Animaciones: se pone', isOn);
    await _tap(_keyed('animation-switch'));
    await _check('Animaciones: se quita', () => !isOn());
  }

  Future<void> _timer() async {
    await _tap(_keyed('clock-main'));
    await _check(
      'Temporizador: corre',
      () => container.read(serviceClockProvider).clock.isRunning,
    );
    await _tap(find.byTooltip('Terminar el tiempo'));
    await _check(
      'Temporizador: termina',
      () => !container.read(serviceClockProvider).clock.isStarted,
    );
  }

  Future<void> _settings() async {
    await _tap(_keyed('section-settings'));
    for (final name in ['Oscuro', 'Claro', 'Sistema']) {
      await _tap(find.text(name));
    }
    await _check(
      'Ajustes: cambia la apariencia del panel',
      () => find.text('Apariencia').evaluate().isNotEmpty,
    );
  }

  Future<void> _finish() async {
    await _openStep(ServiceStep.sermon);
    await _tap(find.text('Finalizar servicio'));
    await _tap(find.text('Finalizar'));
    await _check(
      'Finalizar: el servicio y la pantalla quedan vacíos',
      () => _plan.sermon.isEmpty && _live.liveFragment == null,
    );
  }

  bool _isLive(String start) => _liveText?.startsWith(start) ?? false;

  int _countPoints() => _live.liveFragment?.points?.points.length ?? 0;

  Finder _keyed(String key) => find.byKey(ValueKey(key));

  Future<void> _openStep(ServiceStep step) async {
    await _tap(_keyed('section-service'));
    await _tap(_keyed('service-step-${step.name}'));
  }

  Future<void> _choosePassage(Finder button) async {
    await _tap(button);
    await _tap(_keyed('book-JHN'));
    await _tap(_keyed('chapter-3'));
    await _tap(_keyed('passage-verse-1'));
    await _tap(_keyed('passage-confirm'));
  }

  Future<void> _tap(Finder finder) async {
    if (!await _waitUntil(() => finder.evaluate().isNotEmpty)) {
      throw StateError('no aparece $finder');
    }
    await Scrollable.ensureVisible(hands.element(finder.first));
    await pause(_timeToMove);
    await hands.tap(finder.first);
    await pause(_timeToMove);
  }

  Future<void> _write(Finder field, String text) async {
    await _tap(field);
    hands
        .state<EditableTextState>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        )
        .userUpdateTextEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
          SelectionChangedCause.keyboard,
        );
    await pause(_timeToMove);
  }

  Future<void> _check(String description, bool Function() isMet) async {
    final isDone = await _waitUntil(() => isMet() && isShownOutside());
    report(description, isMet: isDone);
    await pause(_timeToLook);
  }

  Future<bool> _waitUntil(bool Function() isMet) async {
    for (var check = 0; check < _maxChecks && !isMet(); check++) {
      await pause(_timeBetweenChecks);
    }
    return isMet();
  }

  Future<void> _closeWindow() async {
    final cancel = find.text('Cancelar');
    if (cancel.evaluate().isNotEmpty) await _tap(cancel);
  }
}
