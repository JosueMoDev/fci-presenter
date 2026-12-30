import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';

enum CloseChoice { cancel, close, finishAndClose }

Future<CloseChoice> askToFinish(
  BuildContext context, {
  required bool hasOutputs,
}) async {
  const reopening =
      'Si finalizas, la próxima vez la app empieza limpia. '
      'Si no, sigue donde te quedaste.';
  const outputs =
      'Hay pantallas de proyección abiertas. '
      'Si cierras, dejan de mostrar el contenido.';
  final choice = await showDialog<CloseChoice>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.palette.panel,
      title: const Text('¿Finalizar el servicio?'),
      content: Text(hasOutputs ? '$reopening\n\n$outputs' : reopening),
      actions: [
        OutlinedButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(CloseChoice.cancel),
          child: const Text('Cancelar'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(CloseChoice.close),
          child: const Text('Cerrar sin finalizar'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(CloseChoice.finishAndClose),
          child: const Text('Finalizar y cerrar'),
        ),
      ],
    ),
  );
  return choice ?? CloseChoice.cancel;
}
