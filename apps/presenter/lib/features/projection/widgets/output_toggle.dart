import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

class OutputToggle extends ConsumerWidget {
  const new({required this.output, super.key});

  static const double _iconSize = 18;

  final Output output;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outputs = ref.watch(outputsProvider);
    final onPressed = outputs.busyIds.contains(output.id)
        ? null
        : () => unawaited(ref.read(outputsProvider.notifier).toggle(output));

    if (outputs.openIds.contains(output.id)) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: context.palette.accent),
        ),
        onPressed: onPressed,
        icon: const LineIcon(LineIcons.screenOff, size: _iconSize),
        label: const Text('Dejar de proyectar'),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const LineIcon(LineIcons.play, size: _iconSize),
      label: Text(
        output.hasOperator ? 'Proyectar en ventana pequeña' : 'Proyectar',
      ),
    );
  }
}
