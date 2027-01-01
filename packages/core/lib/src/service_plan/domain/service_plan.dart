import 'package:core/src/bible/domain/verse_reference.dart';
import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/service_plan/domain/fixed_contents.dart';
import 'package:core/src/service_plan/domain/sermon.dart';
import 'package:core/src/service_plan/domain/service_item.dart';
import 'package:core/src/service_plan/domain/service_section.dart';
import 'package:core/src/service_plan/domain/service_step.dart';
import 'package:core/src/service_plan/domain/visitors.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_plan.freezed.dart';

@freezed
abstract class ServicePlan with _$ServicePlan {
  const factory({
    @Default(<ServiceItem>[]) List<ServiceItem> items,
    @Default(defaultWelcome) String welcome,
    @Default(Sermon()) Sermon sermon,
    @Default(Visitors()) Visitors visitors,
    @Default(false) bool canRecover,
  }) = _ServicePlan;

  const new _();

  bool get isEmpty => items.isEmpty && sermon.isEmpty && visitors.names.isEmpty;

  ProjectableContent? get reading =>
      itemsIn(ServiceSection.reading).firstOrNull?.content;

  bool isReady(ServiceStep step) => switch (step) {
    ServiceStep.welcome || ServiceStep.announcements => true,
    ServiceStep.reading => reading != null,
    ServiceStep.music => itemsIn(ServiceSection.music).isNotEmpty,
    ServiceStep.sermon => sermon.isComplete,
    ServiceStep.files => itemsIn(ServiceSection.files).isNotEmpty,
  };

  ServicePlan withReading(ProjectableContent reading) => _withSection(
    ServiceSection.reading,
    [ServiceItem(section: ServiceSection.reading, content: reading)],
  );

  List<ServiceItem> itemsIn(ServiceSection section) => [
    for (final item in items)
      if (item.section == section) item,
  ];

  ServicePlan add(ProjectableContent content) {
    final isAlreadyHere = _listed.any(
      (item) => item.content.origin == content.origin,
    );
    if (isAlreadyHere) return this;
    final others = <ServiceItem>[];
    var added = content;
    int? position;
    for (final item in items) {
      final joined = item.section == ServiceSection.reading
          ? null
          : joinReferences(item.content, added);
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

  Iterable<ServiceItem> get _listed =>
      items.where((item) => item.section != ServiceSection.reading);

  ProjectableContent? holderOf(ProjectableContent reference) => _listed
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
