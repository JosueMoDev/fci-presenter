import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';
import 'package:presenter/features/service_plan/service_step_text.dart';

class ServiceFooter extends ConsumerWidget {
  const new({super.key});

  static const double _buttonWidth = 120;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(serviceStepProvider);
    final steps = ref.read(serviceStepProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.large,
        vertical: 12,
      ),
      child: Row(
        children: [
          SizedBox(
            width: _buttonWidth,
            child: OutlinedButton(
              key: const ValueKey('service-back'),
              onPressed: step == ServiceStep.values.first
                  ? null
                  : () => steps.move(-1),
              child: const Text('Atrás'),
            ),
          ),
          Expanded(
            child: Text(
              'Paso ${step.number} de ${ServiceStep.values.length}',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.mutedText),
            ),
          ),
          SizedBox(
            width: _buttonWidth,
            child: step == ServiceStep.values.last
                ? null
                : FilledButton(
                    key: const ValueKey('service-next'),
                    onPressed: () => steps.move(1),
                    child: const Text(
                      'Siguiente',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
