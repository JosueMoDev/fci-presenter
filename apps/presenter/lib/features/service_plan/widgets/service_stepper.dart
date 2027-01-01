import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';
import 'package:presenter/features/service_plan/service_step_text.dart';

class ServiceStepper extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(serviceStepProvider);
    final plan = ref.watch(servicePlanProvider.select((state) => state.plan));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.small,
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final step in ServiceStep.values)
            Expanded(
              child: _Step(
                step: step,
                isActive: step == active,
                isReady: plan.isReady(step),
                isPreviousReady:
                    step.index > 0 &&
                    plan.isReady(ServiceStep.values[step.index - 1]),
                onTap: () => ref.read(serviceStepProvider.notifier).step = step,
              ),
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  new({
    required this.step,
    required this.isActive,
    required this.isReady,
    required this.isPreviousReady,
    required this.onTap,
  }) : super(key: ValueKey('service-step-${step.name}'));

  final ServiceStep step;
  final bool isActive;
  final bool isReady;
  final bool isPreviousReady;
  final VoidCallback onTap;

  String get _description => [
    'Paso ${step.number} de ${ServiceStep.values.length}: ${step.label}',
    if (isReady) 'listo' else 'pendiente',
    if (isActive) 'paso actual',
  ].join(', ');

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: isActive,
    label: _description,
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.small),
        child: Column(
          spacing: 6,
          children: [
            Row(
              spacing: Spacing.small,
              children: [
                _line(
                  context,
                  isVisible: step != ServiceStep.values.first,
                  isReady: isPreviousReady,
                ),
                _StepCircle(
                  number: step.number,
                  isActive: isActive,
                  isReady: isReady,
                ),
                _line(
                  context,
                  isVisible: step != ServiceStep.values.last,
                  isReady: isReady,
                ),
              ],
            ),
            Text(
              step.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive
                    ? context.palette.text
                    : context.palette.mutedText,
                fontWeight: isActive ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _line(
    BuildContext context, {
    required bool isVisible,
    required bool isReady,
  }) => Expanded(
    child: Container(
      height: 2,
      color: !isVisible
          ? null
          : isReady
          ? context.palette.accent
          : context.palette.border,
    ),
  );
}

class _StepCircle extends StatelessWidget {
  const new({
    required this.number,
    required this.isActive,
    required this.isReady,
  });

  static const double _size = 36;

  final int number;
  final bool isActive;
  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? palette.accent
            : isReady
            ? palette.accentSurface
            : null,
        border: Border.all(
          width: 2,
          color: isActive || isReady ? palette.accent : palette.fieldBorder,
        ),
      ),
      child: isReady && !isActive
          ? LineIcon(LineIcons.check, size: 16, color: palette.accent)
          : Text(
              '$number',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isActive ? palette.onAccent : palette.mutedText,
              ),
            ),
    );
  }
}
