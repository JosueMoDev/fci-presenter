import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/animations/widgets/animations_dialog.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/output/animations/animation_style.dart';

class AnimationButton extends ConsumerWidget {
  const new({super.key});

  static const double _iconSize = 18;
  static const double _maxLabelWidth = 124;
  static const double _arrowWidth = 36;
  static const _round = Radius.circular(Spacing.controlRadius);
  static const _left = BorderRadius.horizontal(left: _round);
  static const _right = BorderRadius.horizontal(right: _round);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = ref.watch(animationSwitchProvider);
    final chosen = ref.watch(
      settingsProvider.select((settings) => settings.animation),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 1,
      children: [
        MergeSemantics(
          child: Semantics(
            toggled: isOn,
            label: 'Animación',
            child: Tooltip(
              message: isOn ? 'Quitar la animación' : 'Poner la animación',
              child: OutlinedButton.icon(
                key: const ValueKey('animation-switch'),
                style: _style(context, isOn: isOn, corners: _left),
                onPressed: ref.read(animationSwitchProvider.notifier).toggle,
                icon: const LineIcon(LineIcons.party, size: _iconSize),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxLabelWidth),
                  child: Text(
                    chosen.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ),
        Tooltip(
          message: 'Elegir animación',
          child: OutlinedButton(
            key: const ValueKey('choose-animation'),
            style: _style(context, isOn: isOn, corners: _right).copyWith(
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              fixedSize: const WidgetStatePropertyAll(
                Size(_arrowWidth, Spacing.controlHeight),
              ),
            ),
            onPressed: () => unawaited(chooseAnimation(context, ref)),
            child: const LineIcon(LineIcons.down, size: _iconSize),
          ),
        ),
      ],
    );
  }

  ButtonStyle _style(
    BuildContext context, {
    required bool isOn,
    required BorderRadius corners,
  }) => OutlinedButton.styleFrom(
    minimumSize: const Size(0, Spacing.controlHeight),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    backgroundColor: isOn ? context.palette.accent : context.palette.raised,
    foregroundColor: isOn ? context.palette.onAccent : context.palette.text,
    side: BorderSide(
      color: isOn ? context.palette.accent : context.palette.border,
    ),
    shape: RoundedRectangleBorder(borderRadius: corners),
  );
}
