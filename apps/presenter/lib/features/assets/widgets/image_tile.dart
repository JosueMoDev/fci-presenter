import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/widgets/stored_image_source.dart';

class ImageTile extends StatelessWidget {
  const new({
    required this.image,
    required this.isInUse,
    required this.onUse,
    required this.onDelete,
    this.isMarked,
    this.lock,
    super.key,
  });

  static const int _thumbnailWidth = 440;

  final StoredImage image;
  final bool isInUse;
  final VoidCallback onUse;
  final VoidCallback onDelete;
  final bool? isMarked;
  final String? lock;

  bool get _isHighlighted => isMarked ?? isInUse;

  @override
  Widget build(BuildContext context) => Material(
    color: context.palette.raised,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      side: BorderSide(
        width: 2,
        color: _isHighlighted ? context.palette.accent : context.palette.border,
      ),
    ),
    child: InkWell(
      onTap: onUse,
      child: Semantics(
        checked: isMarked,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: ResizeImage(
                      imageSourceOf(image),
                      width: _thumbnailWidth,
                    ),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Center(child: Text('No se puede abrir')),
                  ),
                  if (isMarked ?? false)
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(Spacing.small),
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: context.palette.accent,
                          child: const LineIcon(
                            LineIcons.check,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Row(
              children: [
                const SizedBox(width: Spacing.small),
                Expanded(
                  child: Text(
                    image.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: lock ?? 'Borrar',
                  onPressed: lock == null ? onDelete : null,
                  icon: const LineIcon(LineIcons.trash, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
