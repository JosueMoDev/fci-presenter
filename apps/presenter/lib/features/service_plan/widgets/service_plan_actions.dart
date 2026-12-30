import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class ServicePlanActions extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(servicePlanProvider);
    final announcements = ref.watch(announcementsProvider).value ?? const [];
    final canFinish = service.items.isNotEmpty || announcements.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(Spacing.medium),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: Spacing.small,
        spacing: Spacing.small,
        children: [
          if (service.hasFailed)
            const Text('No se pudo guardar o abrir el servicio.'),
          if (service.plan.canRecover)
            TextButton.icon(
              onPressed: ref.read(servicePlanProvider.notifier).recover,
              icon: const LineIcon(LineIcons.history),
              label: const Text('Recuperar el anterior'),
            ),
          OutlinedButton.icon(
            onPressed: canFinish
                ? () => _finish(
                    context,
                    ref,
                    itemCount: service.items.length,
                    announcementCount: announcements.length,
                  )
                : null,
            icon: const LineIcon(LineIcons.doneAll),
            label: const Text('Finalizar servicio'),
          ),
        ],
      ),
    );
  }

  Future<void> _finish(
    BuildContext context,
    WidgetRef ref, {
    required int itemCount,
    required int announcementCount,
  }) async {
    final isConfirmed = await askConfirmation(
      context,
      title: '¿Finalizar el servicio?',
      message:
          'Se vaciará Mi servicio ($itemCount) y se quitarán todos los '
          'anuncios ($announcementCount). Las canciones siguen en la '
          'biblioteca.\n\nPodrás recuperarlo hasta que finalices otro '
          'servicio.',
      confirmLabel: 'Finalizar',
    );
    if (!isConfirmed || !context.mounted) return;
    await ref.read(servicePlanProvider.notifier).finish();
    if (!context.mounted || ref.read(servicePlanProvider).hasFailed) return;
    ref
        .read(workspaceProvider.notifier)
        .closeWhere((origin) => origin.module == Announcement.module);
  }
}
