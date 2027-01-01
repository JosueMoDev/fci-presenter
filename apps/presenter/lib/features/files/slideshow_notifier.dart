import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

const generalSlideshow = '';

typedef Slideshows = Map<String, bool>;

final NotifierProvider<SlideshowNotifier, Slideshows> slideshowProvider =
    NotifierProvider(SlideshowNotifier.new);

bool? generalSlideshowOf(Slideshows slideshows) => slideshows[generalSlideshow];

class SlideshowNotifier extends Notifier<Slideshows> {
  final Map<String, Timer> _timers = {};
  final Set<String> _paused = {};

  @override
  Slideshows build() {
    ref
      ..listen(
        projectionProvider,
        (before, after) => _follow(generalSlideshow, before, after),
      )
      ..listen(apartOutputsProvider, (before, after) {
        for (final id in {...?before?.keys, ...after.keys}) {
          _follow(id, before?[id]?.projection, after[id]?.projection);
        }
      })
      ..onDispose(() {
        for (final timer in _timers.values) {
          timer.cancel();
        }
      });
    if (!_isSlideshow(ref.read(projectionProvider))) return const {};
    _paused.add(generalSlideshow);
    return const {generalSlideshow: false};
  }

  void start([String outputId = generalSlideshow]) {
    _paused.remove(outputId);
    _restart(outputId);
  }

  void hold() {
    if (!_isSlideshow(_projectionOf(generalSlideshow))) return;
    _paused.add(generalSlideshow);
    _restart(generalSlideshow);
  }

  void toggle([String outputId = generalSlideshow]) {
    final projection = _projectionOf(outputId);
    final content = projection?.liveContent;
    if (projection == null || content == null) return;
    if (state[outputId] ?? false) {
      _paused.add(outputId);
      return _restart(outputId);
    }
    _paused.remove(outputId);
    if (projection.liveFragment == content.fragments.last) {
      return _project(outputId, content, content.fragments.first);
    }
    if (projection.mode != ProjectionMode.normal) {
      return ref.read(projectionProvider.notifier).toggleMode(projection.mode);
    }
    _restart(outputId);
  }

  void _follow(
    String outputId,
    ProjectionState? before,
    ProjectionState? after,
  ) {
    final hasSameContent =
        before?.liveContent?.origin == after?.liveContent?.origin;
    if (!hasSameContent) _paused.remove(outputId);
    final isSame =
        hasSameContent &&
        before?.liveContent?.interval == after?.liveContent?.interval &&
        before?.liveFragment == after?.liveFragment &&
        before?.mode == after?.mode &&
        _isSlideshow(before) == _isSlideshow(after);
    if (!isSame) _restart(outputId);
  }

  void _restart(String outputId) {
    _timers.remove(outputId)?.cancel();
    final projection = _projectionOf(outputId);
    final interval = projection?.liveContent?.interval;
    if (interval == null || !_isSlideshow(projection)) {
      if (state.containsKey(outputId)) state = {...state}..remove(outputId);
      return;
    }
    final isRunning =
        !_paused.contains(outputId) &&
        projection?.mode == ProjectionMode.normal &&
        projection?.liveFragment != projection?.liveContent?.fragments.last;
    if (isRunning) {
      late final Timer timer;
      timer = Timer(
        interval.duration,
        () => unawaited(_advance(outputId, timer)),
      );
      _timers[outputId] = timer;
    }
    if (state[outputId] != isRunning) state = {...state, outputId: isRunning};
  }

  Future<void> _advance(String outputId, Timer turn) async {
    bool isWanted() => ref.mounted && _timers[outputId] == turn;
    final shown = _projectionOf(outputId)?.liveFragment;
    var next = _after(outputId, shown);
    while (next != null) {
      final picture = next.picture;
      final isReady = picture == null || await _canOpen(picture, isWanted);
      if (!isWanted()) return;
      final content = _projectionOf(outputId)?.liveContent;
      if (isReady && content != null) {
        return _project(outputId, content, next);
      }
      next = _after(outputId, next);
    }
    _paused.add(outputId);
    _restart(outputId);
  }

  Future<bool> _canOpen(Picture picture, bool Function() isWanted) async {
    final image = await ref
        .read(pictureCacheProvider)
        .load(picture, isWanted: isWanted);
    image?.dispose();
    return image != null;
  }

  Fragment? _after(String outputId, Fragment? fragment) {
    final fragments =
        _projectionOf(outputId)?.liveContent?.fragments ?? const <Fragment>[];
    final index = fragments.indexWhere((it) => it == fragment);
    return index < 0 ? null : fragments.elementAtOrNull(index + 1);
  }

  void _project(
    String outputId,
    ProjectableContent content,
    Fragment fragment,
  ) => outputId == generalSlideshow
      ? ref.read(projectionProvider.notifier).project(content, fragment)
      : ref
            .read(apartOutputsProvider.notifier)
            .project(outputId, content, fragment);

  ProjectionState? _projectionOf(String outputId) =>
      outputId == generalSlideshow
      ? ref.read(projectionProvider)
      : ref.read(apartOutputsProvider)[outputId]?.projection;

  bool _isSlideshow(ProjectionState? projection) =>
      projection?.liveContent?.passesAlone ?? false;
}
