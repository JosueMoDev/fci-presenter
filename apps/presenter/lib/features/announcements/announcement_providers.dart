import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AnnouncementRepository> announcementRepositoryProvider =
    Provider((_) => throw UnimplementedError('AnnouncementRepository'));

final Provider<DateTime Function()> clockProvider = Provider(
  (_) => DateTime.now,
);
