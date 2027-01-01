import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/widgets/projection_sample.dart';
import 'package:presenter/features/service_plan/writing/points_writing.dart';

class PointsPreview extends StatelessWidget {
  const new({required this.writing, super.key});

  static const Map<PointsMode, String> _modes = {
    PointsMode.oneByOne: 'Uno por uno',
    PointsMode.adding: 'Se van sumando',
    PointsMode.together: 'Todos juntos',
  };

  final PointsWriting writing;

  @override
  Widget build(BuildContext context) {
    final sermon = writing.sermon;
    final isTogether = sermon.pointsMode == PointsMode.together;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.small,
      children: [
        _label(context, 'Así se ve en la pantalla'),
        _sample(sermon),
        if (!isTogether) _browser(sermon.points.length),
        const SizedBox(height: Spacing.small),
        _label(context, 'Cómo se proyectan'),
        Wrap(
          spacing: Spacing.small,
          runSpacing: Spacing.small,
          children: [
            for (final MapEntry(key: mode, value: label) in _modes.entries)
              ChoiceButton(
                key: ValueKey('points-mode-${mode.name}'),
                label: label,
                height: Spacing.tallControlHeight,
                isSelected: mode == sermon.pointsMode,
                onPressed: () => writing.project(mode),
              ),
          ],
        ),
      ],
    );
  }

  Widget _sample(Sermon sermon) {
    final content = sermon.pointsContent();
    final fragments = content.fragments;
    return ProjectionSample(
      key: const ValueKey('points-sample'),
      content: content,
      fragment: fragments.isEmpty
          ? Fragment(
              id: '',
              text: '',
              layout: FragmentLayout.point,
              points: PointsSlide(
                mode: sermon.pointsMode,
                points: const [],
                topic: sermon.topic.trim(),
              ),
            )
          : fragments[writing.shownPoint.clamp(0, fragments.length - 1)],
    );
  }

  Widget _browser(int count) {
    final shown = writing.shownPoint;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: Spacing.small,
      children: [
        IconButton(
          tooltip: 'Punto anterior',
          onPressed: shown > 0 ? () => writing.browse(-1) : null,
          icon: const LineIcon(LineIcons.left, size: 18),
        ),
        Text(count == 0 ? '' : 'Punto ${shown + 1} de $count'),
        IconButton(
          tooltip: 'Punto siguiente',
          onPressed: shown < count - 1 ? () => writing.browse(1) : null,
          icon: const LineIcon(LineIcons.right, size: 18),
        ),
      ],
    );
  }

  Widget _label(BuildContext context, String text) => Text(
    text,
    style: TextStyle(fontSize: 13, color: context.palette.mutedText),
  );
}
