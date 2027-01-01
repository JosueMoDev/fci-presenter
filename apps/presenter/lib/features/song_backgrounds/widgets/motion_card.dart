import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/sample_card.dart';
import 'package:presenter/features/song_backgrounds/widgets/motion_backdrop.dart';
import 'package:presenter/output/motions/motion_style.dart';

class MotionCard extends StatelessWidget {
  const new({
    required this.motion,
    required this.tempo,
    required this.isSelected,
    required this.onTap,
    this.imageName,
    super.key,
  });

  final BackgroundMotion motion;
  final Tempo tempo;
  final bool isSelected;
  final VoidCallback onTap;
  final String? imageName;

  @override
  Widget build(BuildContext context) => SampleCard(
    label: motion.label,
    isSelected: isSelected,
    onTap: onTap,
    sample: Expanded(
      child: MotionBackdrop(
        motion: motion,
        tempo: tempo,
        imageName: imageName,
        isAnimated: isSelected,
      ),
    ),
  );
}
