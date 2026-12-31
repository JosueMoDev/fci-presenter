import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/focus_border.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';

class ReleaseButton extends ConsumerWidget {
  const new({required this.output, super.key});

  static const double _padding = 8;

  final Output output;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Tooltip(
    message: 'Volver a lo general',
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, Spacing.tallControlHeight),
        padding: const EdgeInsets.symmetric(horizontal: _padding),
      ).withFocusBorder(context),
      onPressed: () =>
          ref.read(apartOutputsProvider.notifier).release(output.id),
      child: const LineIcon(LineIcons.screenPlayOff, size: 20),
    ),
  );
}
