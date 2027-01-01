import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/assets/image_gallery_notifier.dart';

mixin GalleryWork<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool _isBusy = false;
  String? _message;

  bool get isBusy => _isBusy;

  List<Widget> get workStatus => [
    if (_message case final message?)
      Semantics(liveRegion: true, child: Text(message)),
    if (_isBusy) const LinearProgressIndicator(),
  ];

  @override
  void dispose() {
    _forgetThumbnails();
    super.dispose();
  }

  Future<void> addImages() => whileBusy(() async {
    final files = await ref.read(pickImagesProvider)();
    if (files.isEmpty || !mounted) return null;
    final rejected = await ref.read(imageGalleryProvider.notifier).add(files);
    return rejected.isEmpty
        ? null
        : 'No se pudo agregar: ${rejected.join(', ')}. '
              'Deben ser imágenes JPG o PNG que se puedan abrir.';
  });

  Future<void> deleteImage(StoredImage image) async {
    final isConfirmed = await askConfirmation(
      context,
      icon: LineIcons.trash,
      title: 'Borrar ${image.name}',
      message:
          'Se borra de la carpeta de la app. No se puede deshacer. '
          'La imagen original que agregaste no cambia.',
      confirmLabel: 'Borrar',
    );
    if (!isConfirmed || !mounted) return;
    _forgetThumbnails();
    await whileBusy(
      () async => await ref.read(imageGalleryProvider.notifier).delete(image)
          ? null
          : 'No se pudo borrar ${image.name}.',
    );
  }

  Future<void> whileBusy(Future<String?> Function() action) async {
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

  void _forgetThumbnails() => PaintingBinding.instance.imageCache.clear();
}
