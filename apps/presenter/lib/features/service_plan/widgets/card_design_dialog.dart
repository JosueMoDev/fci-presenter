import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/question_dialog.dart';
import 'package:presenter/design_system/sample_card.dart';
import 'package:presenter/features/service_plan/card_design_text.dart';
import 'package:presenter/features/service_plan/live_sermon.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/projection_sample.dart';

Future<void> showCardDesigns(BuildContext context) =>
    showDialog(context: context, builder: (_) => const CardDesignDialog());

class CardDesignDialog extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CardDesignDialog> createState() => _CardDesignDialogState();
}

class _CardDesignDialogState extends ConsumerState<CardDesignDialog> {
  static const double _width = 1160;
  static const double _gap = 14;
  static const double _minCardWidth = 240;
  static const int _maxColumns = 3;

  late final Sermon _sermon = ref.read(servicePlanProvider).plan.sermon;
  late CardDesign _design = _sermon.design;

  @override
  Widget build(BuildContext context) => QuestionDialog(
    title: 'Diseño de la tarjeta',
    detail: 'Todos usan el fondo que tengas elegido.',
    width: _width,
    content: LayoutBuilder(
      builder: (_, constraints) {
        final columns =
            ((constraints.maxWidth + _gap) ~/ (_minCardWidth + _gap)).clamp(
              1,
              _maxColumns,
            );
        final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final design in CardDesign.values)
              SizedBox(width: width, child: _card(design)),
          ],
        );
      },
    ),
    actions: [
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const ValueKey('use-design'),
        onPressed: _use,
        child: const Text('Usar este'),
      ),
    ],
  );

  Widget _card(CardDesign design) => SampleCard(
    key: ValueKey('design-${design.name}'),
    label: design.label,
    isSelected: design == _design,
    autofocus: design == _sermon.design,
    onTap: () => setState(() => _design = design),
    sample: ExcludeSemantics(
      child: ProjectionSample(
        content: cardSampleOf(_sermon.copyWith(design: design)),
        radius: 0,
      ),
    ),
  );

  void _use() {
    changeSermon(ref, (sermon) => sermon.copyWith(design: _design));
    showCardDesign(ref, _design);
    Navigator.of(context).pop();
  }
}
