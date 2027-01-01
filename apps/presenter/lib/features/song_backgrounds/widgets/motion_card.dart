import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/motions/motion_style.dart';
import 'package:presenter/output/output_motion.dart';

class MotionCard extends ConsumerWidget {
  const new({
    required this.motion,
    required this.tempo,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final BackgroundMotion motion;
  final Tempo tempo;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final color = isSelected ? palette.accent : palette.text;
    return Material(
      color: isSelected ? palette.accentSurface : palette.raised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(
          width: 2,
          color: isSelected ? palette.accent : palette.border,
        ),
      ),
      child: MergeSemantics(
        child: Semantics(
          selected: isSelected,
          inMutuallyExclusiveGroup: true,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: OutputMotion(
                    motion: motion,
                    tempo: tempo,
                    style: ref.watch(outputBackgroundProvider),
                    isAnimated: isSelected,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Spacing.small),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          motion.label,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isSelected)
                        LineIcon(LineIcons.check, size: 18, color: color),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
