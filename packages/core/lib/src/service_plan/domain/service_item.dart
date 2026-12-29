import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/service_plan/domain/service_section.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_item.freezed.dart';

@freezed
abstract class ServiceItem with _$ServiceItem {
  const factory({
    required ServiceSection section,
    required ProjectableContent content,
  }) = _ServiceItem;

  factory inItsSection(ProjectableContent content) =>
      ServiceItem(section: ServiceSection.of(content.origin), content: content);
}
