import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AnnouncementRepository> announcementRepositoryProvider =
    Provider((_) => throw UnimplementedError('AnnouncementRepository'));

final StreamProvider<List<Announcement>> announcementsProvider = StreamProvider(
  (ref) => ref.watch(announcementRepositoryProvider).watchAll(),
);

final Provider<DateTime Function()> clockProvider = Provider(
  (_) => DateTime.now,
);
