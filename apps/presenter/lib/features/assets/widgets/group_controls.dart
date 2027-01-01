import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/widgets/pace_picker.dart';

class GroupControls extends StatelessWidget {
  const new({
    required this.count,
    required this.pace,
    required this.onPace,
    required this.onCancel,
    required this.onUse,
    super.key,
  });

  static const List<BackgroundPace> _paces = [
    BackgroundPace.halfMinute,
    BackgroundPace.oneMinute,
    BackgroundPace.fiveMinutes,
    BackgroundPace.tenMinutes,
    BackgroundPace.eachSong,
  ];

  final int count;
  final BackgroundPace pace;
  final ValueChanged<BackgroundPace> onPace;
  final VoidCallback onCancel;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      PacePicker(paces: _paces, selected: pace, onSelect: onPace),
      Row(
        spacing: Spacing.small,
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(switch (count) {
                0 => 'Elige dos o más',
                1 => '1 elegida. Falta otra',
                _ => '$count elegidas',
              }),
            ),
          ),
          TextButton(onPressed: onCancel, child: const Text('Cancelar')),
          FilledButton(
            onPressed: count < BackgroundGroup.minImages ? null : onUse,
            child: const Text('Usar como fondo'),
          ),
        ],
      ),
    ],
  );
}
