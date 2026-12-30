import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/startup/startup_state.dart';

final NotifierProvider<StartupNotifier, StartupState> startupProvider =
    NotifierProvider(StartupNotifier.new);

class StartupNotifier extends Notifier<StartupState> {
  static const _maxWait = Duration(minutes: 3);
  static const _sessionShare = 0.1;
  static const _serviceShare = 0.1;
  static const _biblesShare = 0.75;

  @override
  StartupState build() {
    final timer = Timer(_maxWait, _giveUpWaiting);
    ref.onDispose(timer.cancel);
    unawaited(Future.microtask(() => _load(timer)));
    return const StartupState();
  }

  Future<void> _load(Timer timer) async {
    await Future.wait([_loadService(), _loadBibles()]);
    timer.cancel();
    if (!ref.mounted) return;
    state = StartupState(
      progress: 1,
      isFinished: true,
      isOverdue: state.isOverdue,
    );
  }

  Future<void> _loadService() async {
    await Future.wait([
      _advanceAfter(keepSession(ref.container), _sessionShare),
      _advanceAfter(
        ref.read(servicePlanProvider.notifier).ready,
        _serviceShare,
      ),
    ]);
    if (ref.mounted) startWithWelcome(ref.container);
  }

  Future<void> _loadBibles() async {
    final source = ref.read(bibleSourceProvider);
    final ready = ref.read(bibleProvider.notifier).ready;
    if (await source.versions() case Success(value: final versions)) {
      await Future.wait([
        for (final version in versions)
          _advanceAfter(source.books(version), _biblesShare / versions.length),
      ]);
    }
    await _settled(ready);
  }

  Future<void> _advanceAfter(Future<void> part, double share) async {
    await _settled(part);
    if (!ref.mounted) return;
    state = StartupState(
      progress: state.progress + share,
      isOverdue: state.isOverdue,
    );
  }

  Future<void> _settled(Future<void> part) async {
    try {
      await part;
    } on Object {
      return;
    }
  }

  void _giveUpWaiting() =>
      state = StartupState(progress: state.progress, isOverdue: true);
}
