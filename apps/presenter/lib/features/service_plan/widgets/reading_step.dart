import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/bible_search_button.dart';
import 'package:presenter/features/service_plan/widgets/reading_card.dart';

class ReadingStep extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(
      servicePlanProvider.select((state) => state.plan.reading),
    );
    return reading == null
        ? BibleSearchButton(
            key: const ValueKey('reading-search'),
            confirmLabel: readingLabel,
            onChosen: (chosen) => unawaited(
              ref.read(servicePlanProvider.notifier).useAsReading(chosen),
            ),
          )
        : ReadingCard(reading: reading);
  }
}
