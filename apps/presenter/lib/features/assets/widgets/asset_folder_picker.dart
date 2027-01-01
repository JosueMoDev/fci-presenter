import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/icon_tile.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/asset_providers.dart';

class AssetFolderPicker extends ConsumerWidget {
  const new({
    required this.location,
    required this.isApplied,
    required this.onChoose,
    super.key,
  });

  static const double _padding = 11;
  static const double _minWidthInOneRow = 480;
  static const double _iconSize = 16;
  static const double _folderIconSize = 43;

  final AssetLocation? location;
  final bool isApplied;
  final ValueChanged<AssetLocation> onChoose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(assetFolderStatusProvider(location)).value;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.background,
        border: Border.all(color: context.palette.border),
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth >= _minWidthInOneRow
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _padding,
                  children: [
                    Expanded(child: _folder(context, status)),
                    SizedBox(
                      height: _folderIconSize,
                      child: Center(child: _actions(context, ref, status)),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _padding,
                  children: [
                    _folder(context, status),
                    _actions(context, ref, status),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _folder(BuildContext context, AssetFolderStatus? status) {
    final path = status?.path ?? location?.folder ?? '';
    final detailStyle = TextStyle(
      color: context.palette.mutedText,
      fontSize: 12,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _padding,
      children: [
        const IconTile(LineIcons.folder, size: _folderIconSize),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _folderIconSize),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Carpeta de recursos',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                Tooltip(
                  message: path,
                  child: Text(
                    path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: detailStyle,
                  ),
                ),
                if (status != null && !status.isAvailable)
                  Text(
                    'No se puede usar esta ubicación. '
                    'Elígela de nuevo o elige otra.',
                    style: detailStyle,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _actions(
    BuildContext context,
    WidgetRef ref,
    AssetFolderStatus? status,
  ) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    children: [
      _button(
        context,
        icon: LineIcons.pencil,
        label: 'Cambiar ubicación',
        onPressed: () => unawaited(_choose(context, ref)),
      ),
      _button(
        context,
        icon: LineIcons.openOutside,
        label: 'Abrir carpeta',
        onPressed: isApplied && status != null && status.isAvailable
            ? () => unawaited(_reveal(context, ref, status.path))
            : null,
      ),
    ],
  );

  Widget _button(
    BuildContext context, {
    required LineIcons icon,
    required String label,
    required VoidCallback? onPressed,
  }) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: _padding),
      textStyle: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
    ),
    onPressed: onPressed,
    icon: LineIcon(icon, size: _iconSize),
    label: Text(label),
  );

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
