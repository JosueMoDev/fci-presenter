import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/question_dialog.dart';
import 'package:presenter/features/assets/widgets/folder_route.dart';

Future<bool> askToMoveFolder(
  BuildContext context, {
  required AssetFolderStatus from,
  required AssetFolderStatus to,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (_) => MoveFolderDialog(from: from, to: to),
  );
  return isConfirmed ?? false;
}

class MoveFolderDialog extends StatelessWidget {
  const new({required this.from, required this.to, super.key});

  final AssetFolderStatus from;
  final AssetFolderStatus to;

  @override
  Widget build(BuildContext context) => QuestionDialog(
    icon: LineIcons.folderMove,
    title: 'Mover la carpeta de recursos',
    detail: from.fileCount == 1 ? '1 archivo' : '${from.fileCount} archivos',
    content: FolderRoute(from: from.path, to: to.path),
    actions: [
      OutlinedButton(
        autofocus: true,
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: const Text('Mover'),
      ),
    ],
  );
}
