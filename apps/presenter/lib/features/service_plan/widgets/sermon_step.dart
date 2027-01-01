import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';
import 'package:presenter/features/service_plan/markable_items.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/bible_search_button.dart';
import 'package:presenter/features/service_plan/widgets/entry_form.dart';
import 'package:presenter/features/service_plan/widgets/point_list.dart';
import 'package:presenter/features/service_plan/widgets/project_button.dart';
import 'package:presenter/features/service_plan/widgets/projection_sample.dart';
import 'package:presenter/features/service_plan/widgets/service_item_list.dart';
import 'package:presenter/features/service_plan/widgets/service_text_field.dart';
import 'package:presenter/features/service_plan/widgets/side_by_side.dart';

class SermonStep extends ConsumerWidget {
  const new({required this.firstFieldFocus, super.key});

  final FocusNode firstFieldFocus;

  static const double _sampleWidth = 256;
  static const _cardId = 'sermon-card';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sermon = ref.watch(
      servicePlanProvider.select((state) => state.plan.sermon),
    );
    final service = ref.read(servicePlanProvider.notifier);
    return MarkableList(
      items: [
        ...markablePoints(context, ref, sermon),
        if (sermon.hasCard)
          Markable(
            id: _cardId,
            onProject: () =>
                unawaited(playOrStop(context, sermon.toProjectable())),
            onProjectTo: () =>
                unawaited(chooseAndProject(context, sermon.toProjectable())),
          ),
        ...markableItems(context, ref, ServiceSection.verses),
      ],
      builder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: ServiceTextField(
                  label: 'Tema',
                  fieldKey: const ValueKey('sermon-topic'),
                  focusNode: firstFieldFocus,
                  text: sermon.topic,
                  onChanged: (topic) => unawaited(
                    service.writeSermon(_current(ref).copyWith(topic: topic)),
                  ),
                ),
              ),
              Expanded(
                child: ServiceTextField(
                  label: 'Predica',
                  fieldKey: const ValueKey('sermon-preacher'),
                  text: sermon.preacher,
                  onChanged: (preacher) => unawaited(
                    service.writeSermon(
                      _current(ref).copyWith(preacher: preacher),
                    ),
                  ),
                ),
              ),
            ],
          ),
          _points(context, ref, sermon),
          SideBySide(
            fixedWidth: _sampleWidth,
            isFixedFirst: false,
            fixedChild: _card(context, sermon),
            child: _verses(context, service),
          ),
        ],
      ),
    );
  }

  Sermon _current(WidgetRef ref) => ref.read(servicePlanProvider).plan.sermon;

  Widget _points(BuildContext context, WidgetRef ref, Sermon sermon) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.small,
    children: [
      _label(context, 'Puntos'),
      EntryForm(
        fieldKey: const ValueKey('point-text'),
        buttonKey: const ValueKey('add-point'),
        hint: 'Escribe un punto, o pega varios',
        onAdd: (written) {
          changeSermon(ref, (sermon) => sermon.withPointsFrom(written));
          return null;
        },
      ),
      if (sermon.points.isNotEmpty) PointList(sermon: sermon),
    ],
  );

  Widget _verses(BuildContext context, ServicePlanNotifier service) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.small,
    children: [
      _label(context, 'Versículos'),
      BibleSearchButton(
        key: const ValueKey('verse-search'),
        confirmLabel: verseLabel,
        onChosen: (chosen) => unawaited(service.add(chosen)),
      ),
      const ServiceItemList(section: ServiceSection.verses),
    ],
  );

  Widget _card(BuildContext context, Sermon sermon) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.small,
    children: [
      _label(context, 'Tarjeta en pantalla'),
      MarkFrame(
        id: _cardId,
        child: ProjectionSample(
          key: const ValueKey('sermon-sample'),
          content: sermon.toProjectable(),
        ),
      ),
      projectButton(
        context,
        key: const ValueKey('project-sermon'),
        label: 'Proyectar tarjeta',
        content: sermon.hasCard ? sermon.toProjectable() : null,
      ),
    ],
  );

  Widget _label(BuildContext context, String text) => Text(
    text,
    style: TextStyle(fontSize: 13, color: context.palette.mutedText),
  );
}
