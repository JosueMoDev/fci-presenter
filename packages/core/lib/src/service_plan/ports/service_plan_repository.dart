import 'package:core/src/service_plan/domain/service_item.dart';
import 'package:core/src/service_plan/domain/service_plan.dart';

abstract interface class ServicePlanRepository {
  Future<ServicePlan> load();

  Future<void> saveItems(List<ServiceItem> items);

  Future<void> finish();

  Future<void> recover();
}
