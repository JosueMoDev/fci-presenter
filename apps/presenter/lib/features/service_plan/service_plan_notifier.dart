import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

final Provider<ServicePlanRepository> servicePlanRepositoryProvider = Provider(
  (_) => throw UnimplementedError('ServicePlanRepository'),
);

final NotifierProvider<ServicePlanNotifier, ServicePlanState>
servicePlanProvider = NotifierProvider(ServicePlanNotifier.new);

class ServicePlanState {
  const new({
    this.plan = const ServicePlan(),
    this.isLoaded = false,
    this.hasFailed = false,
  });

  final ServicePlan plan;
  final bool isLoaded;
  final bool hasFailed;

  List<ServiceItem> get items => plan.items;
}

class ServicePlanNotifier extends Notifier<ServicePlanState> {
  late Future<void> ready;

  ServicePlanRepository get _repository =>
      ref.read(servicePlanRepositoryProvider);

  @override
  ServicePlanState build() {
    ready = Future.microtask(() => _reloadAfter(() async {}));
    return const ServicePlanState();
  }

  Future<void> add(ProjectableContent content) =>
      _change((plan) => plan.add(content));

  Future<void> removeAt(ServiceSection section, int index) =>
      _forgettingFiles(() => _change((plan) => plan.removeAt(section, index)));

  Future<void> update(ProjectableContent content) =>
      _forgettingFiles(() => _change((plan) => plan.refresh(content)));

  Future<void> move(ServiceSection section, int from, int to) =>
      _change((plan) => plan.move(section, from, to));

  Future<void> useAsReading(ProjectableContent reading) =>
      _change((plan) => plan.withReading(reading));

  Future<void> writeWelcome(String text) async {
    if (text.trim().isEmpty) return;
    await _save(
      state.plan.copyWith(welcome: text),
      () => _repository.saveWelcome(text),
    );
  }

  Future<void> writeSermon(Sermon sermon) => _save(
    state.plan.copyWith(sermon: sermon),
    () => _repository.saveSermon(sermon),
  );

  Future<void> writeVisitors(Visitors visitors) => _save(
    state.plan.copyWith(visitors: visitors),
    () => _repository.saveVisitors(visitors),
  );

  void refresh(ProjectableContent content) =>
      _show(state.plan.refresh(content));

  void forget(ContentOrigin origin) => _show(state.plan.forget(origin));

  Future<bool> finish() async {
    final previous = await _finishedItems();
    final isFinished = await _forgettingFiles(
      () => _reloadAfter(_repository.finish),
      alsoIn: previous,
    );
    if (!isFinished) return false;
    ref.read(projectionProvider.notifier).clear();
    ref.read(animationSwitchProvider.notifier).turnOff();
    ref
        .read(workspaceProvider.notifier)
        .closeWhere(
          (origin) =>
              origin.module == Announcement.module ||
              origin.module == ServiceFile.module,
        );
    return true;
  }

  Future<void> recover() => _reloadAfter(_repository.recover);

  Future<List<ServiceItem>> _finishedItems() async {
    try {
      return await _repository.finishedItems();
    } on Exception {
      return const [];
    }
  }

  Future<T> _forgettingFiles<T>(
    Future<T> Function() action, {
    List<ServiceItem> alsoIn = const [],
  }) async {
    final before = _filesIn([...state.items, ...alsoIn]);
    final result = await action();
    if (before.isNotEmpty) await _deleteUnused(before);
    return result;
  }

  Future<void> _deleteUnused(Set<String> names) async {
    try {
      final current = await _repository.load();
      final finished = await _repository.finishedItems();
      final unused = names.difference(
        _filesIn([...current.items, ...finished]),
      );
      if (!ref.mounted) return;
      final store = ref.read(assetStoreProvider);
      for (final name in unused) {
        await store.delete(name);
      }
    } on Exception {
      return;
    }
  }

  Set<String> _filesIn(List<ServiceItem> items) =>
      ServiceFile.namesIn(items.map((item) => item.content));

  Future<void> _change(ServicePlan Function(ServicePlan plan) edit) {
    final plan = edit(state.plan);
    return _save(plan, () => _repository.saveItems(plan.items));
  }

  Future<void> _save(ServicePlan plan, Future<void> Function() write) async {
    if (!state.isLoaded) return;
    _show(plan);
    try {
      await write();
    } on Exception {
      _fail();
    }
  }

  Future<bool> _reloadAfter(Future<void> Function() action) async {
    try {
      await action();
      final plan = await _repository.load();
      if (!ref.mounted) return false;
      state = ServicePlanState(plan: plan, isLoaded: true);
      return true;
    } on Exception {
      _fail();
      return false;
    }
  }

  void _show(ServicePlan plan) =>
      state = ServicePlanState(plan: plan, isLoaded: state.isLoaded);

  void _fail() {
    if (!ref.mounted) return;
    state = ServicePlanState(
      plan: state.plan,
      isLoaded: state.isLoaded,
      hasFailed: true,
    );
  }
}
