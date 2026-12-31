import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/focus_border.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/widgets/text_size_dialog.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

class TextSizeButton extends ConsumerWidget {
  const new({required this.output, this.isCompact = false, super.key});

  static const _notSaved =
      'No se pudo guardar el tamaño. Vale hasta cerrar la app.';

  static const double _padding = 12;
  static const double _compactPadding = 8;

  final Output output;
  final bool isCompact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(
      settingsProvider.select((settings) => settings.textSizeOf(output.id)),
    );
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, Spacing.tallControlHeight),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? _compactPadding : _padding,
        ),
      ).withFocusBorder(context),
      onPressed: () => unawaited(_choose(context, ref, size)),
      child: Text(
        'Aa',
        semanticsLabel: 'Tamaño del texto en ${output.name}, ${size.percent} %',
      ),
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    OutputTextSize current,
  ) async {
    final settings = ref.read(settingsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final chosen = await askTextSize(context, output: output, current: current);
    if (chosen == null) return;
    final isSaved = await settings.resizeText(output.id, chosen);
    if (isSaved || !messenger.mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text(_notSaved)));
  }
}
