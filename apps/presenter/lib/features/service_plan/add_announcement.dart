import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

enum AddedAnnouncement { added, empty, repeated, failed }

Future<AddedAnnouncement> addAnnouncement(WidgetRef ref, String text) async {
  final written = _keyOf(text);
  if (written.isEmpty) return AddedAnnouncement.empty;
  final plan = ref.read(servicePlanProvider).plan;
  final isRepeated = [
    offeringAnnouncement.toProjectable(),
    for (final item in plan.itemsIn(ServiceSection.announcements)) item.content,
  ].any((content) => _textsOf(content).any((it) => _keyOf(it) == written));
  if (isRepeated) return AddedAnnouncement.repeated;

  final service = ref.read(servicePlanProvider.notifier);
  final result = await SaveAnnouncement(
    ref.read(announcementRepositoryProvider),
  )(text: text);
  switch (result) {
    case Success(:final value):
      await service.add(value.toProjectable());
      return AddedAnnouncement.added;
    case Failure():
      return AddedAnnouncement.failed;
  }
}

Iterable<String> _textsOf(ProjectableContent content) => [
  content.title,
  content.fragments.map((fragment) => fragment.text).join(' '),
];

String _keyOf(String text) {
  final words = searchWords(text);
  return words.isEmpty ? text.trim() : words.join(' ');
}
