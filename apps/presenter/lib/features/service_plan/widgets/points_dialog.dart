import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/question_dialog.dart';
import 'package:presenter/features/service_plan/live_sermon.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/widgets/two_columns.dart';
import 'package:presenter/features/service_plan/writing/citation_notices.dart';
import 'package:presenter/features/service_plan/writing/cited_passages.dart';
import 'package:presenter/features/service_plan/writing/points_editor.dart';
import 'package:presenter/features/service_plan/writing/points_preview.dart';
import 'package:presenter/features/service_plan/writing/points_writing.dart';

Future<void> showPoints(BuildContext context, {String? at}) => showDialog(
  context: context,
  barrierDismissible: false,
  builder: (_) => PointsDialog(at: at),
);

class PointsDialog extends ConsumerStatefulWidget {
  const new({this.at, super.key});

  final String? at;

  @override
  ConsumerState<PointsDialog> createState() => _PointsDialogState();
}

class _PointsDialogState extends ConsumerState<PointsDialog> {
  static const double _width = 1120;
  static const double _minWidthSideBySide = 820;

  late final _writing = PointsWriting(
    sermon: ref.read(servicePlanProvider).plan.sermon,
    at: widget.at,
  );
  final _cancel = FocusNode();
  Set<WrittenCitation> _accepted = const {};

  @override
  void dispose() {
    _writing.dispose();
    _cancel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _writing,
    builder: (context, _) {
      final points = _writing.sermon.points;
      return QuestionDialog(
        title: 'Puntos de la predicación',
        detail:
            'Cada renglón es un punto. '
            'Puedes pegarlos todos desde WhatsApp o Word.',
        width: _width,
        sideAction: Text(switch (points.length) {
          0 => 'Sin puntos',
          1 => '1 punto',
          final count => '$count puntos',
        }, style: TextStyle(color: context.palette.mutedText)),
        content: TwoColumns(
          minWidth: _minWidthSideBySide,
          leftFlex: 616,
          rightFlex: 432,
          left: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              PointsEditor(writing: _writing, onLeave: _cancel.requestFocus),
              CitationNotices(
                points: points,
                accepted: _accepted,
                onAccept: (citation) =>
                    setState(() => _accepted = {..._accepted, citation}),
              ),
            ],
          ),
          right: PointsPreview(writing: _writing),
        ),
        actions: [
          OutlinedButton(
            key: const ValueKey('cancel-points'),
            focusNode: _cancel,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const ValueKey('save-points'),
            onPressed: _save,
            child: const Text('Guardar'),
          ),
        ],
      );
    },
  );

  void _save() {
    final Sermon(:points, :pointsMode) = _writing.sermon;
    changeSermon(
      ref,
      (sermon) => sermon.copyWith(points: points, pointsMode: pointsMode),
    );
    showSavedPoints(ref);
    unawaited(_addVerses(points));
    Navigator.of(context).pop();
  }

  Future<void> _addVerses(List<SermonPoint> points) async {
    final books = _accepted.map((citation) => citation.book).toList();
    final cited = citationsInPoints(points, books);
    final verses = [
      for (final citation in _accepted)
        if (cited.contains(citation))
          ?ref.read(citedPassageProvider(citation)).value,
    ];
    final service = ref.read(servicePlanProvider.notifier);
    for (final verse in verses) {
      await service.add(verse);
    }
  }
}
