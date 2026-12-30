import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/service_title.dart';

class ServiceHeader extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(servicePlanProvider);
    final announcements = ref.watch(announcementsProvider).value ?? const [];
    final canFinish = !service.plan.isEmpty || announcements.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.large,
        vertical: 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.small,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: Spacing.small,
            children: [
              Semantics(
                header: true,
                child: Text(
                  ref.watch(serviceTitleProvider),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Wrap(
                spacing: Spacing.small,
                children: [
                  if (service.plan.canRecover)
                    TextButton(
                      onPressed: ref.read(servicePlanProvider.notifier).recover,
                      child: const Text('Recuperar el anterior'),
                    ),
                  OutlinedButton(
                    onPressed: canFinish
                        ? () => _finish(
                            context,
                            ref,
                            itemCount: service.items.length,
                            announcementCount: announcements.length,
                          )
                        : null,
                    child: const Text('Finalizar servicio'),
                  ),
                ],
              ),
            ],
          ),
          if (service.hasFailed)
            const Text('No se pudo guardar o abrir el servicio.'),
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
          'biblioteca y en pantalla queda solo el fondo.\n\n'
          'Podrás recuperarlo hasta que finalices otro servicio.',
      confirmLabel: 'Finalizar',
    );
    if (!isConfirmed || !context.mounted) return;
    await ref.read(servicePlanProvider.notifier).finish();
  }
}
