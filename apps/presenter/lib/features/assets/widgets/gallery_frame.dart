import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class GalleryFrame extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.detail,
    super.key,
  });

  final String title;
  final String? detail;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.palette.panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Spacing.panelRadius),
    ),
    child: SizedBox(
      width: 800,
      height: 600,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.medium,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (detail case final detail?)
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: context.palette.mutedText),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar',
                  icon: const LineIcon(LineIcons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    ),
  );
}
