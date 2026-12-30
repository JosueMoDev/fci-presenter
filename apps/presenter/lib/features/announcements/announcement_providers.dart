import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final Provider<AnnouncementRepository> announcementRepositoryProvider =
    Provider((_) => throw UnimplementedError('AnnouncementRepository'));

final StreamProvider<List<Announcement>> announcementsProvider = StreamProvider(
  (ref) => ref.watch(announcementRepositoryProvider).watchAll(),
);

final ProviderFamily<AnnouncementKind, String> announcementKindProvider =
    Provider.family(
      (ref, id) =>
          (ref.watch(announcementsProvider).value ?? const [])
              .where((announcement) => announcement.id == id)
              .firstOrNull
              ?.kind ??
          AnnouncementKind.notice,
    );

final Provider<DateTime Function()> clockProvider = Provider(
  (_) => DateTime.now,
);
