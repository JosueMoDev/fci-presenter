import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/widgets/output_grid.dart';

class OutputsPanel extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outputs = ref.watch(outputsProvider);
    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(Spacing.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Pantallas de proyección',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: Spacing.small / 2),
          Text(
            'Se detectan solas al conectarlas. Elige dónde proyectar.',
            style: TextStyle(color: context.palette.mutedText),
          ),
          if (outputs.hasFailed)
            const Padding(
              padding: EdgeInsets.only(top: Spacing.medium),
              child: Text('No se pudo cambiar la salida. Intenta de nuevo.'),
            ),
          const SizedBox(height: Spacing.large),
          if (outputs.connected.isEmpty)
            const Text('Conecta un proyector o un monitor externo.')
          else
            OutputGrid(outputs: outputs.connected, openIds: outputs.openIds),
        ],
      ),
    );
  }
}
