import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/assets/image_gallery_notifier.dart';
import 'package:presenter/features/assets/widgets/image_tile.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

Future<void> showImageGallery(BuildContext context) =>
    showDialog(context: context, builder: (_) => const ImageGalleryDialog());

class ImageGalleryDialog extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ImageGalleryDialog> createState() => _ImageGalleryDialogState();
}

class _ImageGalleryDialogState extends ConsumerState<ImageGalleryDialog> {
  static const double _maxTileWidth = 220;

  bool _isBusy = false;
  String? _message;

  @override
  void dispose() {
    _forgetThumbnails();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = _message;
    return Dialog(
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
                    child: Text(
                      'Imágenes de fondo',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const LineIcon(LineIcons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Expanded(child: _content()),
              if (message != null) Text(message),
              if (_isBusy) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final gallery = ref.watch(imageGalleryProvider);
    final images = gallery.value;
    if (images == null) {
      return Center(
        child: gallery.isLoading
            ? const CircularProgressIndicator()
            : const Text(
                'La carpeta de imágenes no está disponible. '
                'Revísala en Ajustes.',
              ),
      );
    }
    final addButton = FilledButton.icon(
      onPressed: _isBusy ? null : () => unawaited(_add()),
      icon: const LineIcon(LineIcons.add),
      label: const Text('Agregar imágenes'),
    );
    if (images.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Spacing.medium,
        children: [const Text('Todavía no hay imágenes.'), addButton],
      );
    }
    final background = ref.watch(backgroundImageProvider);
    final inUse = background?.image == null ? null : background?.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        Expanded(
          child: GridView(
            primary: false,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: _maxTileWidth,
              mainAxisSpacing: Spacing.medium,
              crossAxisSpacing: Spacing.medium,
              childAspectRatio: 1.35,
            ),
            children: [
              for (final image in images)
                ImageTile(
                  key: ValueKey('image-${image.name}'),
                  image: image,
                  isInUse: image.name == inUse,
                  onUse: () => unawaited(_use(image)),
                  onDelete: () => unawaited(_delete(image)),
                ),
            ],
          ),
        ),
        Align(alignment: Alignment.centerRight, child: addButton),
      ],
    );
  }

  Future<void> _add() => _whileBusy(() async {
    final files = await ref.read(pickImagesProvider)();
    if (files.isEmpty || !mounted) return null;
    final rejected = await ref.read(imageGalleryProvider.notifier).add(files);
    return rejected.isEmpty
        ? null
        : 'No se pudo agregar: ${rejected.join(', ')}. '
              'Deben ser imágenes JPG o PNG que se puedan abrir.';
  });

  Future<void> _use(StoredImage image) => _whileBusy(() async {
    final isShown = await ref
        .read(backgroundImageProvider.notifier)
        .use(image.name);
    if (!isShown) return 'No se pudo abrir ${image.name}.';
    if (mounted) Navigator.of(context).pop();
    return null;
  });

  Future<void> _delete(StoredImage image) async {
    final isConfirmed = await askConfirmation(
      context,
      title: 'Borrar ${image.name}',
      message:
          'Se borra de la carpeta de la app. No se puede deshacer. '
          'La imagen original que agregaste no cambia.',
      confirmLabel: 'Borrar',
    );
    if (!isConfirmed || !mounted) return;
    _forgetThumbnails();
    await _whileBusy(
      () async => await ref.read(imageGalleryProvider.notifier).delete(image)
          ? null
          : 'No se pudo borrar ${image.name}.',
    );
  }

  void _forgetThumbnails() => PaintingBinding.instance.imageCache.clear();

  Future<void> _whileBusy(Future<String?> Function() action) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _message = null;
    });
    String? message;
    try {
      message = await action();
    } on Exception {
      message = 'No se pudo completar. Intenta de nuevo.';
    }
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _message = message;
    });
  }
}
