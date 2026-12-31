import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/widgets/play_control.dart';
import 'package:presenter/features/video/widgets/video_stand_in.dart';

class VideoSummary extends StatelessWidget {
  const new({required this.content, super.key});

  static const _size = Size(320, 180);

  final ProjectableContent content;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.medium,
      children: [
        SizedBox.fromSize(size: _size, child: const VideoStandIn()),
        PlayControl(
          content: content,
          label: 'Reproducir',
          builder: (_, action) => FilledButton.icon(
            onPressed: action.onPressed,
            icon: LineIcon(action.icon, size: 18),
            label: Text(action.label),
          ),
        ),
      ],
    ),
  );
}
