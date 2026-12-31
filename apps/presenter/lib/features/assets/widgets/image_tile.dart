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
    super.key,
  });

  static const int _thumbnailWidth = 440;

  final StoredImage image;
  final bool isInUse;
  final VoidCallback onUse;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Material(
    color: context.palette.raised,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      side: BorderSide(
        width: 2,
        color: isInUse ? context.palette.accent : context.palette.border,
      ),
    ),
    child: InkWell(
      onTap: onUse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image(
              image: ResizeImage(imageSourceOf(image), width: _thumbnailWidth),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Center(child: Text('No se puede abrir')),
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
                tooltip: isInUse
                    ? 'Está en uso. Elige otro fondo para borrarla'
                    : 'Borrar',
                onPressed: isInUse ? null : onDelete,
                icon: const LineIcon(LineIcons.trash, size: 18),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
