import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/widgets/output_toggle.dart';

class OutputsPanel extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outputs = ref.watch(outputsProvider);
    return ListView(
      primary: false,
      padding: const EdgeInsets.all(Spacing.medium),
      children: [
        Text(
          'Pantallas de proyección',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: Spacing.small),
        Text(
          'Se detectan solas al conectarlas. Elige dónde proyectar.',
          style: TextStyle(color: context.palette.mutedText),
        ),
        if (outputs.hasFailed)
          const Padding(
            padding: EdgeInsets.only(top: Spacing.medium),
            child: Text('No se pudo cambiar la salida. Intenta de nuevo.'),
          ),
        if (outputs.connected.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: Spacing.medium),
            child: Text('Conecta un proyector o un monitor externo.'),
          ),
        for (final output in outputs.connected)
          _OutputCard(
            output: output,
            isOpen: outputs.openIds.contains(output.id),
          ),
      ],
    );
  }
}

class _OutputCard extends StatelessWidget {
  const new({required this.output, required this.isOpen});

  final Output output;
  final bool isOpen;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: Spacing.medium),
    padding: const EdgeInsets.all(Spacing.medium),
    decoration: BoxDecoration(
      color: isOpen ? context.palette.accentSurface : context.palette.raised,
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      border: Border.all(
        color: isOpen ? context.palette.accent : context.palette.border,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.small,
      children: [
        Text(output.name),
        Text(
          '${output.width} × ${output.height} px',
          style: TextStyle(color: context.palette.mutedText),
        ),
        OutputToggle(output: output),
      ],
    ),
  );
}
