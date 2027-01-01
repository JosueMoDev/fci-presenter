import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/widgets/points_dialog.dart';
import 'package:presenter/features/service_plan/widgets/service_row.dart';

class PointList extends StatefulWidget {
  const new({required this.sermon, super.key});

  static const double headingHeight = 24;

  final Sermon sermon;

  @override
  State<PointList> createState() => _PointListState();
}

class _PointListState extends State<PointList> {
  static const double _emptyHeight = 48;

  final _opener = FocusNode();

  @override
  void dispose() {
    _opener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.sermon.points;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.small,
      children: [
        SizedBox(
          height: PointList.headingHeight,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Puntos',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.palette.mutedText,
                  ),
                ),
              ),
              if (points.isNotEmpty) _editButton(context),
            ],
          ),
        ),
        if (points.isEmpty) _writeButton(context),
        for (final (index, point) in points.indexed)
          MarkFrame(
            id: point.id,
            child: _PointRow(
              key: ValueKey('point-$index'),
              sermon: widget.sermon,
              index: index,
            ),
          ),
      ],
    );
  }

  Widget _editButton(BuildContext context) => TextButton.icon(
    key: const ValueKey('edit-points'),
    focusNode: _opener,
    onPressed: _open,
    style: TextButton.styleFrom(
      minimumSize: const Size(0, PointList.headingHeight),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.small),
      foregroundColor: context.palette.accent,
      textStyle: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    icon: const LineIcon(LineIcons.pencil, size: 16),
    label: const Text('Editar'),
  );

  Widget _writeButton(BuildContext context) => OutlinedButton.icon(
    key: const ValueKey('write-points'),
    focusNode: _opener,
    onPressed: _open,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(_emptyHeight),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
      foregroundColor: context.palette.mutedText,
      side: BorderSide(color: context.palette.fieldBorder),
    ),
    icon: const LineIcon(LineIcons.pencil, size: 18),
    label: const Text('Escribir los puntos'),
  );

  Future<void> _open() async {
    await showPoints(context);
    if (mounted) _opener.requestFocus();
  }
}

class _PointRow extends ConsumerWidget {
  const new({required this.sermon, required this.index, super.key});

  static const double _numberWidth = 20;

  final Sermon sermon;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = sermon.points[index];
    final content = sermon.pointsContent();
    final fragment = fragmentOf(sermon, point);
    return ServiceRow(
      title: point.text,
      isLive: ref.watch(
        projectionProvider.select(
          (state) => isRowLive(state, content, fragment),
        ),
      ),
      leading: SizedBox(
        width: _numberWidth,
        child: Text(
          '${index + 1}',
          style: TextStyle(
            color: context.palette.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      content: content,
      fragment: fragment,
      hasLiveButton: true,
      onOpen: () => unawaited(showPoints(context, at: point.id)),
    );
  }
}
