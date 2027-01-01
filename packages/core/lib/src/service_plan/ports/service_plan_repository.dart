import 'package:core/src/service_plan/domain/sermon.dart';
import 'package:core/src/service_plan/domain/service_item.dart';
import 'package:core/src/service_plan/domain/service_plan.dart';
import 'package:core/src/service_plan/domain/visitors.dart';

abstract interface class ServicePlanRepository {
  Future<ServicePlan> load();

  Future<List<ServiceItem>> finishedItems();

  Future<void> saveItems(List<ServiceItem> items);

  Future<void> saveWelcome(String text);

  Future<void> saveSermon(Sermon sermon);

  Future<void> saveVisitors(Visitors visitors);

  Future<void> finish();

  Future<void> recover();
}
