import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/confirmation_dialog.dart';
import 'package:presenter/features/assets/asset_folder_notifier.dart';
import 'package:presenter/features/assets/asset_providers.dart';
import 'package:presenter/features/assets/widgets/moving_screen.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

const _notSaved =
    'No se pudieron guardar los ajustes. Valen hasta cerrar la app.';

Future<String?> applySettings(
  BuildContext context,
  WidgetRef ref,
  AppSettings next,
) async {
  final location = ref.read(settingsProvider).assetLocation;
  if (next.assetLocation == location) {
    final isSaved = await ref.read(settingsProvider.notifier).apply(next);
    return isSaved ? null : _notSaved;
  }
  final store = ref.read(assetStoreProvider);
  final folder = ref.read(assetFolderProvider.notifier);
  final before = await store.inspect(location);
  final after = await store.inspect(next.assetLocation);
  if (!after.isAvailable) {
    return 'No se puede usar esa ubicación. No cambió nada.';
  }
  if (before.path == after.path) {
    return await folder.startIn(next) ? null : _notSaved;
  }
  if (!context.mounted) return null;
  if (!before.isAvailable) {
    final isConfirmed = await _confirmWithoutPrevious(context, before, after);
    if (!isConfirmed) return null;
    return await folder.startIn(next) ? null : _notSaved;
  }
  if (!await _confirmMove(context, before, after) || !context.mounted) {
    return null;
  }
  final outcome = await showMoving(
    context,
    (onProgress) => folder.moveTo(next, onProgress),
  );
  return switch (outcome) {
    MoveOutcome.moved => 'Las imágenes ahora están en ${after.path}',
    MoveOutcome.keptPrevious =>
      'Las imágenes ahora están en ${after.path}. '
          'La carpeta anterior no se borró porque tiene algo más.',
    MoveOutcome.failed =>
      'No se pudieron mover las imágenes. Siguen en ${before.path}',
  };
}

Future<bool> _confirmMove(
  BuildContext context,
  AssetFolderStatus before,
  AssetFolderStatus after,
) => askConfirmation(
  context,
  title: 'Mover la carpeta de imágenes',
  message:
      'De: ${before.path}\nA: ${after.path}\nImágenes: ${before.imageCount}\n\n'
      'La app no se puede usar mientras copia. La carpeta anterior se borra '
      'solo después de comprobar todas las copias. Lo que está en vivo sigue '
      'en pantalla.',
  confirmLabel: 'Mover',
);

Future<bool> _confirmWithoutPrevious(
  BuildContext context,
  AssetFolderStatus before,
  AssetFolderStatus after,
) => askConfirmation(
  context,
  title: 'La carpeta anterior no está disponible',
  message:
      'Sus imágenes no se pueden copiar y se quedan donde están: '
      '${before.path}\n\nLa app usará ${after.path}',
  confirmLabel: 'Usar la nueva',
);
