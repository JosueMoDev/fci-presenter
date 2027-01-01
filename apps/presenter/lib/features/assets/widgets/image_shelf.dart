import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/image_gallery_notifier.dart';
import 'package:presenter/features/assets/widgets/image_tile.dart';
import 'package:presenter/features/song_backgrounds/song_backgrounds_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/themes/background_group_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

class ImageShelf extends ConsumerWidget {
  const new({
    required this.marked,
    required this.onUse,
    required this.onDelete,
    required this.onAdd,
    required this.footer,
    super.key,
  });

  static const double _maxTileWidth = 220;

  final Set<String>? marked;
  final ValueChanged<StoredImage> onUse;
  final ValueChanged<StoredImage> onDelete;
  final VoidCallback? onAdd;
  final Widget Function(Widget addButton, List<String> marked) footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      onPressed: onAdd,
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
    final marked = this.marked;
    final inUse = _inUse(ref);
    final songs = _songsByImage(ref);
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
                  isInUse: inUse.contains(image.name),
                  lock: inUse.contains(image.name)
                      ? 'Está en uso. Elige otro fondo para borrarla'
                      : _lockOf(ref, songs[image.name]),
                  isMarked: marked?.contains(image.name),
                  onUse: () => onUse(image),
                  onDelete: () => onDelete(image),
                ),
            ],
          ),
        ),
        footer(addButton, [
          for (final image in images)
            if (marked?.contains(image.name) ?? false) image.name,
        ]),
      ],
    );
  }

  Set<String> _inUse(WidgetRef ref) {
    final background = ref.watch(backgroundImageProvider);
    return {
      if (background?.image != null) ?background?.name,
      ...?ref.watch(backgroundGroupProvider)?.images,
    };
  }

  Map<String, String> _songsByImage(WidgetRef ref) => {
    for (final MapEntry(key: songId, value: background)
        in ref.watch(songBackgroundsProvider).entries)
      for (final name in background.imageNames) name: songId,
  };

  String? _lockOf(WidgetRef ref, String? songId) {
    if (songId == null) return null;
    final title = ref.watch(songProvider(songId)).value?.title;
    return title == null
        ? 'La usa una canción. Cambia su fondo para borrarla'
        : 'La usa «$title». Cambia su fondo para borrarla';
  }
}
