import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';

Future<void> confirmAndDelete(
  BuildContext context,
  ProjectableContent content,
) async {
  final container = ProviderScope.containerOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final origin = content.origin;

  final isConfirmed = await askConfirmation(
    context,
    title: '¿Borrar "${content.title}"?',
    message:
        'Se borrará de la biblioteca y de Mi servicio. '
        'No se puede deshacer.',
    confirmLabel: 'Borrar',
  );
  if (!isConfirmed) return;

  try {
    origin.module == Announcement.module
        ? await container.read(announcementRepositoryProvider).delete(origin.id)
        : await container.read(songRepositoryProvider).delete(origin.id);
  } on Exception {
    messenger.showSnackBar(
      const SnackBar(content: Text('No se pudo borrar. Intenta de nuevo.')),
    );
    return;
  }

  container.read(servicePlanProvider.notifier).forget(origin);
  if (container.read(openContentProvider)?.origin == origin) {
    container.read(openContentProvider.notifier).close();
  }
}
