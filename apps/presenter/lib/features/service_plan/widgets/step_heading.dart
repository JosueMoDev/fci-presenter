import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/service_plan/service_step_text.dart';

class StepHeading extends StatelessWidget {
  const new({required this.step, super.key});

  static const double _titleSize = 18;

  final ServiceStep step;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Semantics(
        header: true,
        child: Text(
          step.label,
          style: const TextStyle(
            fontSize: _titleSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      Text(step.help, style: TextStyle(color: context.palette.mutedText)),
    ],
  );
}
