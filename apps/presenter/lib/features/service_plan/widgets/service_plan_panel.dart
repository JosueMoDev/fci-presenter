import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';
import 'package:presenter/features/service_plan/service_step_notifier.dart';
import 'package:presenter/features/service_plan/widgets/announcements_step.dart';
import 'package:presenter/features/service_plan/widgets/files_step.dart';
import 'package:presenter/features/service_plan/widgets/music_step.dart';
import 'package:presenter/features/service_plan/widgets/reading_step.dart';
import 'package:presenter/features/service_plan/widgets/sermon_step.dart';
import 'package:presenter/features/service_plan/widgets/service_footer.dart';
import 'package:presenter/features/service_plan/widgets/service_header.dart';
import 'package:presenter/features/service_plan/widgets/service_stepper.dart';
import 'package:presenter/features/service_plan/widgets/step_heading.dart';
import 'package:presenter/features/service_plan/widgets/welcome_step.dart';

class ServicePlanPanel extends ConsumerWidget {
  const new({required this.searchFocus, super.key});

  final FocusNode searchFocus;

  static const double _minContentHeight = 400;
  static const double _minHeightWithFixedTop = 360;
  static const List<Widget> _top = [
    ServiceHeader(),
    Divider(),
    ServiceStepper(),
    Divider(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(serviceStepProvider);
    return TallControls(
      child: LayoutBuilder(
        builder: (_, constraints) {
          final hasFixedTop = constraints.maxHeight >= _minHeightWithFixedTop;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasFixedTop) ..._top,
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _minContentHeight,
                  ),
                  child: SingleChildScrollView(
                    key: PageStorageKey('service-${step.name}'),
                    primary: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [if (!hasFixedTop) ..._top, _content(step)],
                    ),
                  ),
                ),
              ),
              const Divider(),
              const ServiceFooter(),
            ],
          );
        },
      ),
    );
  }

  Widget _content(ServiceStep step) => Padding(
    padding: const EdgeInsets.all(Spacing.large),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.large,
      children: [
        if (step != ServiceStep.sermon) StepHeading(step: step),
        switch (step) {
          ServiceStep.welcome => WelcomeStep(firstFieldFocus: searchFocus),
          ServiceStep.reading => const ReadingStep(),
          ServiceStep.music => MusicStep(searchFocus: searchFocus),
          ServiceStep.sermon => SermonStep(firstFieldFocus: searchFocus),
          ServiceStep.announcements => AnnouncementsStep(
            firstFieldFocus: searchFocus,
          ),
          ServiceStep.files => FilesStep(addFocus: searchFocus),
        },
      ],
    ),
  );
}
