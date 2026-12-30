import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<ServiceStepNotifier, ServiceStep> serviceStepProvider =
    NotifierProvider(ServiceStepNotifier.new);

class ServiceStepNotifier extends Notifier<ServiceStep> {
  @override
  ServiceStep build() => ServiceStep.values.first;

  ServiceStep get step => state;

  set step(ServiceStep step) => state = step;

  void move(int distance) {
    final next = state.index + distance;
    if (next < 0 || next >= ServiceStep.values.length) return;
    state = ServiceStep.values[next];
  }
}
