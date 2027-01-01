import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/sermon_points.dart';
import 'package:presenter/features/service_plan/widgets/live_frame.dart';
import 'package:presenter/features/service_plan/widgets/service_text_field.dart';

class PointEditor extends ConsumerWidget {
  const new({
    required this.point,
    required this.number,
    required this.isLive,
    super.key,
  });

  final SermonPoint point;
  final int number;
  final bool isLive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => ref.read(editedPointProvider.notifier).id = null;
    return LiveFrame(
      isLive: isLive,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.small,
          children: [
            ServiceTextField(
              label: 'Punto $number',
              fieldKey: const ValueKey('point-edit-text'),
              text: point.text,
              autofocus: true,
              onChanged: (text) =>
                  _change(ref, (point) => point.copyWith(text: text)),
              onSubmitted: close,
            ),
            ServiceTextField(
              label: 'Explicación (opcional)',
              fieldKey: const ValueKey('point-edit-detail'),
              text: point.detail,
              onChanged: (detail) =>
                  _change(ref, (point) => point.copyWith(detail: detail)),
              onSubmitted: close,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                key: const ValueKey('point-edit-done'),
                onPressed: close,
                child: const Text('Listo'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _change(WidgetRef ref, SermonPoint Function(SermonPoint point) edit) =>
      changeSermon(ref, (sermon) {
        final current = sermon.points
            .where((it) => it.id == point.id)
            .firstOrNull;
        return current == null ? sermon : sermon.withPoint(edit(current));
      });
}
