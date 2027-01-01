import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/choice_button.dart';
import 'package:presenter/design_system/spacing.dart';

class PacePicker extends StatelessWidget {
  const new({
    required this.paces,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final List<BackgroundPace> paces;
  final BackgroundPace selected;
  final ValueChanged<BackgroundPace> onSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Spacing.small,
    runSpacing: Spacing.small,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('Cambiar'),
      for (final pace in paces)
        ChoiceButton(
          key: ValueKey('pace-${pace.name}'),
          label: _labelOf(pace),
          isSelected: pace == selected,
          onPressed: () => onSelect(pace),
        ),
    ],
  );

  String _labelOf(BackgroundPace pace) => switch (pace) {
    BackgroundPace.halfMinute => 'Cada 30 s',
    BackgroundPace.oneMinute => 'Cada 1 min',
    BackgroundPace.fiveMinutes => 'Cada 5 min',
    BackgroundPace.tenMinutes => 'Cada 10 min',
    BackgroundPace.eachSong => 'Con cada canción',
    BackgroundPace.eachLine => 'Con cada línea',
  };
}
