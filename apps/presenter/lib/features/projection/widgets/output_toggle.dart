import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/kept_focus.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';

class OutputToggle extends ConsumerWidget {
  const new({required this.output, this.isCompact = false, super.key});

  static const double _iconSize = 18;
  static const _minSize = Size(0, Spacing.tallControlHeight);
  static const _padding = EdgeInsets.symmetric(horizontal: 12);
  static const _compactPadding = EdgeInsets.symmetric(horizontal: 10);
  static const _labelStyle = TextStyle(fontWeight: FontWeight.w600);
  static const _smallWindow = 'Proyectar en ventana pequeña';

  final Output output;
  final bool isCompact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outputs = ref.watch(outputsProvider);
    final onPressed = outputs.busyIds.contains(output.id)
        ? null
        : () => unawaited(ref.read(outputsProvider.notifier).toggle(output));

    return KeptFocus(
      isEnabled: onPressed != null,
      builder: (focusNode) => outputs.openIds.contains(output.id)
          ? _stop(context, focusNode, onPressed)
          : _start(focusNode, onPressed),
    );
  }

  Widget _stop(
    BuildContext context,
    FocusNode focusNode,
    VoidCallback? onPressed,
  ) => OutlinedButton.icon(
    focusNode: focusNode,
    style: OutlinedButton.styleFrom(
      minimumSize: _minSize,
      padding: isCompact ? _compactPadding : _padding,
      side: BorderSide(color: context.palette.accent),
    ),
    onPressed: onPressed,
    icon: isCompact
        ? null
        : const LineIcon(LineIcons.screenOff, size: _iconSize),
    label: const Text('Dejar de proyectar', style: _labelStyle),
  );

  Widget _start(FocusNode focusNode, VoidCallback? onPressed) {
    final button = FilledButton.icon(
      focusNode: focusNode,
      style: FilledButton.styleFrom(minimumSize: _minSize, padding: _padding),
      onPressed: onPressed,
      icon: const LineIcon(LineIcons.play, size: _iconSize),
      label: output.hasOperator
          ? const Text(
              'Ventana pequeña',
              semanticsLabel: _smallWindow,
              style: _labelStyle,
            )
          : const Text('Proyectar', style: _labelStyle),
    );
    return output.hasOperator
        ? Tooltip(message: _smallWindow, child: button)
        : button;
  }
}
