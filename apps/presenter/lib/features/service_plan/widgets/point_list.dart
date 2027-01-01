import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/last_point_notifier.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/widgets/point_editor.dart';
import 'package:presenter/features/service_plan/widgets/service_row.dart';

class PointList extends ConsumerWidget {
  const new({required this.sermon, super.key});

  static const double _numberWidth = 20;

  final Sermon sermon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = sermon.pointsContent();
    final edited = ref.watch(editedPointProvider);
    return CustomScrollView(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverReorderableList(
          itemCount: sermon.points.length,
          onReorderItem: (from, to) =>
              changeSermon(ref, (sermon) => sermon.withPointMoved(from, to)),
          itemBuilder: (context, index) {
            final point = sermon.points[index];
            return Padding(
              key: ValueKey('drag-point-${point.id}'),
              padding: const EdgeInsets.only(bottom: Spacing.small),
              child: ReorderableDragStartListener(
                index: index,
                enabled: sermon.points.length > 1 && edited != point.id,
                child: MarkFrame(
                  id: point.id,
                  child: _row(
                    context,
                    ref,
                    index,
                    content,
                    isEdited: edited == point.id,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    int index,
    ProjectableContent content, {
    required bool isEdited,
  }) {
    final point = sermon.points[index];
    final isLive = ref.watch(
      projectionProvider.select((state) => isPointLive(state, point.id)),
    );
    if (isEdited) {
      return PointEditor(point: point, number: index + 1, isLive: isLive);
    }
    final isLast = ref.watch(lastPointProvider) == point.id;
    void edit() {
      FocusManager.instance.primaryFocus?.unfocus();
      ref.read(editedPointProvider.notifier).id = point.id;
    }

    return ServiceRow(
      key: ValueKey('point-$index'),
      title: point.text,
      subtitle: point.detail.trim().isEmpty ? null : point.detail,
      note: isLast ? 'Último proyectado' : null,
      isLive: isLive,
      leading: SizedBox(
        width: _numberWidth,
        child: Text(
          '${index + 1}',
          style: TextStyle(color: context.palette.mutedText),
        ),
      ),
      content: content,
      fragment: content.fragments[index],
      onOpen: edit,
      onEdit: edit,
      onRemove: () => removePoint(ref, point.id),
    );
  }
}
