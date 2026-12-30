import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/icon_tile.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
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

  static const double _width = 522;
  static const double _radius = 20;
  static const double _iconSize = 48;
  static const double _headerGap = 14;
  static const double _footerPadding = 15;

  final AssetFolderStatus from;
  final AssetFolderStatus to;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.palette.panel,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(_radius),
    ),
    child: SizedBox(
      width: _width,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(Spacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Spacing.large - Spacing.small / 2,
                children: [
                  _header(context),
                  FolderRoute(from: from.path, to: to.path),
                ],
              ),
            ),
            const Divider(),
            _footer(context),
          ],
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    spacing: _headerGap,
    children: [
      const IconTile(LineIcons.folderMove, size: _iconSize),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mover la carpeta de recursos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Text(
              from.fileCount == 1 ? '1 archivo' : '${from.fileCount} archivos',
              style: TextStyle(color: context.palette.mutedText, fontSize: 14),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _footer(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Spacing.large,
      vertical: _footerPadding,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: Spacing.small,
      children: [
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
    ),
  );
}
