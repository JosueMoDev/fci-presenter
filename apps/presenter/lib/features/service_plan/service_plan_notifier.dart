import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      _change((plan) => plan.removeAt(section, index));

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

  void refresh(ProjectableContent content) =>
      _show(state.plan.refresh(content));

  void forget(ContentOrigin origin) => _show(state.plan.forget(origin));

  Future<bool> finish() async {
    if (!await _reloadAfter(_repository.finish)) return false;
    ref.read(projectionProvider.notifier).clear();
    ref
        .read(workspaceProvider.notifier)
        .closeWhere((origin) => origin.module == Announcement.module);
    return true;
  }

  Future<void> recover() => _reloadAfter(_repository.recover);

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
