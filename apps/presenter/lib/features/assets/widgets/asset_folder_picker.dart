import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/asset_providers.dart';

class AssetFolderPicker extends ConsumerWidget {
  const new({
    required this.location,
    required this.isApplied,
    required this.onChoose,
    super.key,
  });

  final AssetLocation? location;
  final bool isApplied;
  final ValueChanged<AssetLocation> onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(assetFolderStatusProvider(location)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Spacing.small,
      children: [
        SelectableText(status?.path ?? location?.folder ?? ''),
        Text(
          status == null ? 'Revisando la carpeta…' : _describe(status),
          style: TextStyle(color: context.palette.mutedText, fontSize: 12),
        ),
        Wrap(
          spacing: Spacing.small,
          runSpacing: Spacing.small,
          children: [
            OutlinedButton(
              onPressed: () => unawaited(_choose(context, ref)),
              child: const Text('Cambiar ubicación'),
            ),
            OutlinedButton(
              onPressed: isApplied && status != null && status.isAvailable
                  ? () => unawaited(_reveal(context, ref, status.path))
                  : null,
              child: const Text('Abrir carpeta'),
            ),
          ],
        ),
      ],
    );
  }

  String _describe(AssetFolderStatus status) {
    final count = status.imageCount;
    if (count == null) {
      return 'No se puede usar esta ubicación. Elígela de nuevo o elige otra.';
    }
    if (!isApplied) return 'Las imágenes se moverán aquí al aplicar.';
    return switch (count) {
      0 => 'Todavía no tiene imágenes.',
      1 => '1 imagen',
      _ => '$count imágenes',
    };
  }

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final chosen = await ref.read(locationAccessProvider).choose();
    if (chosen != null && context.mounted) onChoose(chosen);
  }

  Future<void> _reveal(BuildContext context, WidgetRef ref, String path) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await ref.read(locationAccessProvider).reveal(path)) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('No se pudo abrir la carpeta.')),
    );
  }
}
