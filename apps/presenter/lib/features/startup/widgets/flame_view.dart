import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/startup/widgets/loading_flame.dart';

class FlameView extends StatelessWidget {
  const new({
    required this.progress,
    required this.label,
    this.onFilled,
    super.key,
  });

  static const fillTime = Duration(milliseconds: 400);

  final double progress;
  final String label;
  final VoidCallback? onFilled;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Spacing.medium,
        children: [
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: progress),
            duration: fillTime,
            onEnd: onFilled,
            builder: (_, progress, _) => LoadingFlame(progress: progress),
          ),
          Text(label, style: const TextStyle(fontSize: 16, letterSpacing: 3)),
        ],
      ),
    ),
  );
}
