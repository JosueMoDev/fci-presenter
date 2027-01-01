import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/service_plan/card_design_text.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';
import 'package:presenter/features/service_plan/markable_items.dart';
import 'package:presenter/features/service_plan/play_item.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/bible_search_button.dart';
import 'package:presenter/features/service_plan/widgets/card_design_dialog.dart';
import 'package:presenter/features/service_plan/widgets/point_list.dart';
import 'package:presenter/features/service_plan/widgets/preacher_title_menu.dart';
import 'package:presenter/features/service_plan/widgets/project_button.dart';
import 'package:presenter/features/service_plan/widgets/projection_sample.dart';
import 'package:presenter/features/service_plan/widgets/service_item_list.dart';
import 'package:presenter/features/service_plan/widgets/service_text_field.dart';
import 'package:presenter/features/service_plan/widgets/side_by_side.dart';
import 'package:presenter/features/service_plan/widgets/step_heading.dart';
import 'package:presenter/features/service_plan/widgets/two_columns.dart';

class SermonStep extends ConsumerWidget {
  const new({required this.firstFieldFocus, super.key});

  final FocusNode firstFieldFocus;

  static const double _cardWidth = 300;
  static const double _textGap = 8;
  static const _cardId = 'sermon-card';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sermon = ref.watch(
      servicePlanProvider.select((state) => state.plan.sermon),
    );
    return MarkableList(
      items: [
        if (sermon.hasCard)
          Markable(
            id: _cardId,
            onProject: () =>
                unawaited(playOrStop(context, sermon.toProjectable())),
            onProjectTo: () =>
                unawaited(chooseAndProject(context, sermon.toProjectable())),
          ),
        ...markablePoints(context, sermon),
        ...markableItems(context, ref, ServiceSection.verses),
      ],
      builder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.large,
        children: [
          SideBySide(
            fixedWidth: _cardWidth,
            isFixedFirst: false,
            spacing: Spacing.large,
            fixedChild: _card(context, sermon),
            child: _writing(ref, sermon),
          ),
          TwoColumns(
            left: PointList(sermon: sermon),
            right: _verses(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _writing(WidgetRef ref, Sermon sermon) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: [
      const StepHeading(step: ServiceStep.sermon),
      ServiceTextField(
        label: 'Tema',
        fieldKey: const ValueKey('sermon-topic'),
        focusNode: firstFieldFocus,
        hint: 'Tema de la predicación',
        text: sermon.topic,
        onChanged: (topic) =>
            changeSermon(ref, (sermon) => sermon.copyWith(topic: topic)),
      ),
      ServiceTextField(
        label: 'Predica',
        fieldKey: const ValueKey('sermon-preacher'),
        hint: 'Nombre',
        text: sermon.preacher,
        prefixWidth: PreacherTitleMenu.width + _textGap,
        prefix: PreacherTitleMenu(
          selected: sermon.shownTitle,
          onSelect: (title) =>
              changeSermon(ref, (sermon) => sermon.copyWith(title: title)),
        ),
        onChanged: (name) =>
            changeSermon(ref, (sermon) => sermon.withPreacher(name)),
      ),
    ],
  );

  Widget _verses(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.small,
    children: [
      SizedBox(
        height: PointList.headingHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: _label(context, 'Versículos'),
        ),
      ),
      BibleSearchButton(
        key: const ValueKey('verse-search'),
        confirmLabel: verseLabel,
        onChosen: (chosen) =>
            unawaited(ref.read(servicePlanProvider.notifier).add(chosen)),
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
          content: cardSampleOf(sermon),
        ),
      ),
      OutlinedButtonTheme(
        data: OutlinedButtonThemeData(
          style: const ButtonStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 14),
            ),
          ).merge(Theme.of(context).outlinedButtonTheme.style),
        ),
        child: Wrap(
          spacing: Spacing.small,
          runSpacing: Spacing.small,
          children: [
            projectButton(
              context,
              key: const ValueKey('project-sermon'),
              content: sermon.hasCard ? sermon.toProjectable() : null,
            ),
            OutlinedButton.icon(
              key: const ValueKey('change-design'),
              onPressed: () => unawaited(showCardDesigns(context)),
              icon: const LineIcon(LineIcons.grid, size: 18),
              label: const Text('Cambiar diseño'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _label(BuildContext context, String text) => Text(
    text,
    style: TextStyle(fontSize: 13, color: context.palette.mutedText),
  );
}
