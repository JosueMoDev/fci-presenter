import 'package:core/src/bible/domain/verse_reference.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/service_plan/domain/service_item.dart';
import 'package:core/src/service_plan/domain/service_section.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_plan.freezed.dart';

@freezed
abstract class ServicePlan with _$ServicePlan {
  const factory({
    @Default(<ServiceItem>[]) List<ServiceItem> items,
    @Default(false) bool canRecover,
  }) = _ServicePlan;

  const new _();

  List<ServiceItem> itemsIn(ServiceSection section) => [
    for (final item in items)
      if (item.section == section) item,
  ];

  ServicePlan add(ProjectableContent content) {
    final others = <ServiceItem>[];
    var added = content;
    int? position;
    for (final item in items) {
      final joined = joinReferences(item.content, added);
      if (joined == null) {
        others.add(item);
      } else {
        position ??= others.length;
        added = joined;
      }
    }
    return copyWith(
      items: others
        ..insert(position ?? others.length, ServiceItem.inItsSection(added)),
    );
  }

  ProjectableContent? holderOf(ProjectableContent reference) => items
      .map((item) => item.content)
      .where((content) => joinReferences(content, reference) == content)
      .firstOrNull;

  ServicePlan removeAt(ServiceSection section, int index) =>
      _withSection(section, itemsIn(section)..removeAt(index));

  ServicePlan move(ServiceSection section, int from, int to) {
    final sectionItems = itemsIn(section);
    final moved = sectionItems.removeAt(from);
    return _withSection(section, sectionItems..insert(to, moved));
  }

  ServicePlan useAsWelcome(int announcementIndex) {
    final announcements = itemsIn(ServiceSection.announcements);
    final welcome = announcements.removeAt(announcementIndex);
    final previous = itemsIn(ServiceSection.welcome);
    return _withSection(ServiceSection.welcome, [
      welcome.copyWith(section: ServiceSection.welcome),
    ])._withSection(ServiceSection.announcements, [
      for (final item in previous)
        item.copyWith(section: ServiceSection.announcements),
      ...announcements,
    ]);
  }

  ServicePlan refresh(ProjectableContent content) => copyWith(
    items: [
      for (final item in items)
        if (item.content.origin == content.origin)
          item.copyWith(content: content)
        else
          item,
    ],
  );

  ServicePlan forget(ContentOrigin origin) => copyWith(
    items: [
      for (final item in items)
        if (item.content.origin != origin) item,
    ],
  );

  ServicePlan _withSection(
    ServiceSection changed,
    List<ServiceItem> sectionItems,
  ) => copyWith(
    items: [
      for (final section in ServiceSection.values)
        ...section == changed ? sectionItems : itemsIn(section),
    ],
  );
}
