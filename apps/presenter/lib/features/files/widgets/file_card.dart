import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/content_count_label.dart';
import 'package:presenter/features/files/widgets/picture_thumbnail.dart';
import 'package:presenter/features/service_plan/widgets/live_frame.dart';
import 'package:presenter/features/service_plan/widgets/play_control.dart';
import 'package:presenter/features/service_plan/widgets/project_to_button.dart';
import 'package:presenter/features/video/widgets/video_stand_in.dart';

class FileCard extends StatelessWidget {
  const new({
    required this.content,
    required this.isLive,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  static const double _videoAspectRatio = 16 / 9;

  final ProjectableContent content;
  final bool isLive;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => LiveFrame(
    isLive: isLive,
    onTap: onOpen,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_preview() case final preview?)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(Spacing.controlRadius),
            ),
            child: preview,
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [_title(context), _actions(context)],
          ),
        ),
      ],
    ),
  );

  Widget? _preview() => switch (content.fragments.firstOrNull) {
    Fragment(:final picture?) => PictureThumbnail(picture: picture),
    Fragment(video: _?) => const AspectRatio(
      aspectRatio: _videoAspectRatio,
      child: VideoStandIn(),
    ),
    _ => null,
  };

  LineIcons get _icon => ServiceFile.isVideo(content)
      ? LineIcons.film
      : ServiceFile.isPdf(content)
      ? LineIcons.document
      : LineIcons.image;

  Widget _title(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Spacing.small,
    children: [
      LineIcon(_icon, size: 20, color: context.palette.accent),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (isLive)
              const LiveLabel()
            else
              Text(
                contentCountLabel(content),
                style: TextStyle(
                  fontSize: 13,
                  color: context.palette.mutedText,
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _actions(BuildContext context) => Row(
    children: [
      Expanded(
        child: PlayControl(
          content: content,
          label: 'Reproducir',
          builder: (_, action) => OutlinedButton.icon(
            onPressed: action.onPressed,
            icon: LineIcon(action.icon, size: 18),
            label: Text(action.label),
          ),
        ),
      ),
      ProjectToButton(content: content),
      IconButton(
        tooltip: 'Quitar del servicio',
        color: context.palette.mutedText,
        icon: const LineIcon(LineIcons.close, size: 18),
        onPressed: onRemove,
      ),
    ],
  );
}
