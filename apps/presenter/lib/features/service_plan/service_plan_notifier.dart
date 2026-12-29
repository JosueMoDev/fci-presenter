import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<ServicePlanNotifier, List<ProjectableContent>>
servicePlanProvider = NotifierProvider(ServicePlanNotifier.new);

class ServicePlanNotifier extends Notifier<List<ProjectableContent>> {
  @override
  List<ProjectableContent> build() => const [];

  void add(ProjectableContent content) => state = [...state, content];

  void removeAt(int index) => state = [...state]..removeAt(index);

  void move(int from, int to) {
    final items = [...state];
    final moved = items.removeAt(from);
    state = items..insert(to, moved);
  }
}
