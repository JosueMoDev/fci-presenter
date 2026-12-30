import 'package:core/core.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

List<String> outputChanges(OutputsState before, OutputsState after) {
  bool isIn(List<Output> outputs, Output output) =>
      outputs.any((other) => other.id == output.id);

  return [
    for (final output in before.connected)
      if (!isIn(after.connected, output)) '${output.name}, desconectada',
    for (final output in after.connected)
      if (!isIn(before.connected, output)) '${output.name}, conectada',
    for (final output in after.connected)
      if (after.openIds.contains(output.id) !=
          before.openIds.contains(output.id))
        if (after.openIds.contains(output.id))
          '${output.name}, proyectando'
        else
          '${output.name}, sin proyectar',
  ];
}
