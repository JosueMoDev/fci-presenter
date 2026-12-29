import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

class OutputToggle extends ConsumerWidget {
  const new({required this.output, super.key});

  final Output output;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outputs = ref.watch(outputsProvider);
    final onPressed = outputs.isBusy
        ? null
        : () => unawaited(ref.read(outputsProvider.notifier).toggle(output));

    if (outputs.openIds.contains(output.id)) {
      return FilledButton(
        onPressed: onPressed,
        child: const Text('Cerrar salida'),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      child: Text(
        output.hasOperator ? 'Abrir en ventana pequeña' : 'Abrir salida',
      ),
    );
  }
}
