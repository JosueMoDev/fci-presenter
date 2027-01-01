import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class LiveSummary extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(
      projectionProvider.select((state) => state.liveContent?.title),
    );
    final outputs = ref.watch(outputsProvider);
    final isProjecting = outputs.connected.any(
      (output) => outputs.openIds.contains(output.id),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(switch (title) {
          null => 'Nada en vivo',
          final title when isProjecting => 'En vivo: $title',
          final title => 'Preparado: $title',
        }),
        if (outputs.hasFailed)
          Semantics(
            liveRegion: true,
            child: const Text(
              'No se pudo cambiar la salida. Intenta de nuevo.',
            ),
          ),
      ],
    );
  }
}
