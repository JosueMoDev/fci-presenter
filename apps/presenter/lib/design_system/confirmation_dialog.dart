import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/question_dialog.dart';

Future<bool> askConfirmation(
  BuildContext context, {
  required LineIcons icon,
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => QuestionDialog.message(
      icon: icon,
      title: title,
      message: message,
      actions: [
        OutlinedButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
