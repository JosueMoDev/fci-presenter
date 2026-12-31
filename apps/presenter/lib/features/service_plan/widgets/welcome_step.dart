import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/project_button.dart';
import 'package:presenter/features/service_plan/widgets/projection_sample.dart';
import 'package:presenter/features/service_plan/widgets/service_text_field.dart';
import 'package:presenter/features/service_plan/widgets/side_by_side.dart';

class WelcomeStep extends ConsumerStatefulWidget {
  const new({required this.firstFieldFocus, super.key});

  final FocusNode firstFieldFocus;

  @override
  ConsumerState<WelcomeStep> createState() => _WelcomeStepState();
}

class _WelcomeStepState extends ConsumerState<WelcomeStep> {
  static const double _sampleWidth = 340;
  static const _messageLines = 4;

  String? _written;

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(
      servicePlanProvider.select((state) => state.plan.welcome),
    );
    final text = _written ?? saved;
    final content = welcomeContent(text);
    return MarkableList(
      items: [
        if (text.trim().isNotEmpty)
          Markable(
            id: content.origin,
            onProject: () => unawaited(projectItem(context, content)),
            onProjectTo: () => unawaited(chooseAndProject(context, content)),
          ),
      ],
      builder: (_, _) => SideBySide(
        fixedWidth: _sampleWidth,
        fixedChild: MarkFrame(
          id: content.origin,
          child: ProjectionSample(
            key: const ValueKey('welcome-sample'),
            content: content,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            ServiceTextField(
              label: 'Mensaje',
              fieldKey: const ValueKey('welcome-text'),
              focusNode: widget.firstFieldFocus,
              text: saved,
              lines: _messageLines,
              onChanged: _write,
            ),
            projectButton(
              context,
              key: const ValueKey('project-welcome'),
              content: text.trim().isEmpty ? null : content,
            ),
          ],
        ),
      ),
    );
  }

  void _write(String text) {
    setState(() => _written = text);
    unawaited(ref.read(servicePlanProvider.notifier).writeWelcome(text));
  }
}
