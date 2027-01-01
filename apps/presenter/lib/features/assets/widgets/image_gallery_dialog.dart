import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/widgets/gallery_frame.dart';
import 'package:presenter/features/assets/widgets/gallery_work.dart';
import 'package:presenter/features/assets/widgets/group_controls.dart';
import 'package:presenter/features/assets/widgets/image_shelf.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';

Future<void> showImageGallery(BuildContext context) =>
    showDialog(context: context, builder: (_) => const ImageGalleryDialog());

class ImageGalleryDialog extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ImageGalleryDialog> createState() => _ImageGalleryDialogState();
}

class _ImageGalleryDialogState extends ConsumerState<ImageGalleryDialog>
    with GalleryWork {
  Set<String>? _marked;
  BackgroundPace _pace = BackgroundPace.oneMinute;

  @override
  void initState() {
    super.initState();
    final group = ref.read(backgroundGroupProvider);
    if (group == null) return;
    _marked = group.images.toSet();
    _pace = group.pace;
  }

  @override
  Widget build(BuildContext context) => GalleryFrame(
    title: 'Imágenes de fondo',
    children: [
      Expanded(
        child: ImageShelf(
          marked: _marked,
          onUse: _choose,
          onDelete: (image) => unawaited(deleteImage(image)),
          onAdd: isBusy ? null : () => unawaited(addImages()),
          footer: _footer,
        ),
      ),
      ...workStatus,
    ],
  );

  Widget _footer(Widget addButton, List<String> marked) => _marked == null
      ? Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: Spacing.small,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _marked = const {}),
              child: const Text('Elegir varias'),
            ),
            addButton,
          ],
        )
      : GroupControls(
          count: marked.length,
          pace: _pace,
          onPace: (pace) => setState(() => _pace = pace),
          onCancel: () => setState(() => _marked = null),
          onUse: isBusy ? null : () => unawaited(_useGroup(marked)),
        );

  void _choose(StoredImage image) {
    final marked = _marked;
    if (marked == null) return unawaited(_use(image));
    setState(
      () => _marked = marked.contains(image.name)
          ? ({...marked}..remove(image.name))
          : {...marked, image.name},
    );
  }

  Future<void> _use(StoredImage image) => whileBusy(() async {
    final isShown = await ref
        .read(backgroundGroupProvider.notifier)
        .useOnly(image.name);
    if (!isShown) return 'No se pudo abrir ${image.name}.';
    if (mounted) Navigator.of(context).pop();
    return null;
  });

  Future<void> _useGroup(List<String> names) => whileBusy(() async {
    final isShown = await ref
        .read(backgroundGroupProvider.notifier)
        .use(BackgroundGroup(images: names, pace: _pace));
    if (!isShown) return 'No se pudo abrir ninguna de las elegidas.';
    if (mounted) Navigator.of(context).pop();
    return null;
  });
}
