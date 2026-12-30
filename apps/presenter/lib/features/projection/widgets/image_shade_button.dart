import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/focus_border.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/widgets/image_shade_dialog.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

class ImageShadeButton extends ConsumerWidget {
  const new({required this.output, super.key});

  static const _name = 'Degradado de la imagen';
  static const _notSaved =
      'No se pudo guardar el degradado. Vale hasta cerrar la app.';
  static const double _iconSize = 18;
  static const double _padding = 12;

  final Output output;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shade = ref.watch(
      settingsProvider.select((settings) => settings.imageShadeOf(output.id)),
    );
    return Tooltip(
      message: _name,
      excludeFromSemantics: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, Spacing.tallControlHeight),
          padding: const EdgeInsets.symmetric(horizontal: _padding),
        ).withFocusBorder(context),
        onPressed: () => unawaited(_choose(context, ref, shade)),
        child: Semantics(
          label: '$_name, ${shade.percent} %',
          child: const LineIcon(LineIcons.translucent, size: _iconSize),
        ),
      ),
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    ImageShade current,
  ) async {
    final settings = ref.read(settingsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final chosen = await askImageShade(
      context,
      output: output,
      current: current,
    );
    if (chosen == null) return;
    final isSaved = await settings.shadeImage(output.id, chosen);
    if (isSaved || !messenger.mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text(_notSaved)));
  }
}
