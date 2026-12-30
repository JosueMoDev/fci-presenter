import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  Future<void> useAsWelcome(int announcementIndex) =>
      _change((plan) => plan.useAsWelcome(announcementIndex));

  void refresh(ProjectableContent content) =>
      _show(state.plan.refresh(content));

  void forget(ContentOrigin origin) => _show(state.plan.forget(origin));

  Future<void> finish() => _reloadAfter(_repository.finish);

  Future<void> recover() => _reloadAfter(_repository.recover);

  Future<void> _change(ServicePlan Function(ServicePlan plan) edit) async {
    if (!state.isLoaded) return;
    final plan = edit(state.plan);
    _show(plan);
    try {
      await _repository.saveItems(plan.items);
    } on Exception {
      _fail();
    }
  }

  Future<void> _reloadAfter(Future<void> Function() action) async {
    try {
      await action();
      final plan = await _repository.load();
      if (!ref.mounted) return;
      state = ServicePlanState(plan: plan, isLoaded: true);
    } on Exception {
      _fail();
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
