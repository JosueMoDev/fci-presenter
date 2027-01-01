import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_failure_text.dart';
import 'package:presenter/features/bible/passage_provider.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/bible_search_button.dart';
import 'package:presenter/features/service_plan/widgets/live_frame.dart';
import 'package:presenter/features/service_plan/widgets/project_button.dart';

class ReadingCard extends ConsumerWidget {
  const new({required this.reading})
    : super(key: const ValueKey('reading-card'));

  final ProjectableContent reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passage = passageOf(reading.origin);
    final result = passage == null
        ? null
        : ref.watch(passageProvider(passage)).value;
    final isLive = ref.watch(
      projectionProvider.select((state) => isLiveIn(state, reading.origin)),
    );
    return MarkFrame(
      id: reading.origin,
      child: LiveFrame(
        isLive: isLive,
        onTap: () => unawaited(openItem(context, reading)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      reading.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isLive) const LiveLabel(),
                ],
              ),
              Text(
                switch (result) {
                  Success(:final value) => value.fragments.first.text,
                  Failure(:final reason) => bibleFailureText(reason),
                  null => '',
                },
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  color: context.palette.mutedText,
                ),
              ),
              Wrap(
                spacing: Spacing.small,
                runSpacing: Spacing.small,
                children: [
                  projectButton(
                    context,
                    key: const ValueKey('project-reading'),
                    content: reading,
                  ),
                  BibleSearchButton(
                    key: const ValueKey('change-reading'),
                    shortLabel: 'Cambiar',
                    confirmLabel: readingLabel,
                    onChosen: (chosen) => unawaited(
                      ref
                          .read(servicePlanProvider.notifier)
                          .useAsReading(chosen),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
