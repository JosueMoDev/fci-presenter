import 'dart:async';

import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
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
        FilledButton.icon(
          onPressed: () => unawaited(projectItem(context, content)),
          icon: const LineIcon(LineIcons.play, size: 18),
          label: const Text('Reproducir'),
        ),
      ],
    ),
  );
}
