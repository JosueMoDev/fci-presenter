import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/widgets/live_frame.dart';
import 'package:presenter/features/service_plan/widgets/play_control.dart';
import 'package:presenter/features/service_plan/widgets/project_to_button.dart';

class ServiceRow extends StatelessWidget {
  const new({
    required this.title,
    required this.isLive,
    required this.content,
    this.fragment,
    this.canProject = true,
    this.hasLiveButton = false,
    this.leading,
    this.subtitle,
    this.note,
    this.onEdit,
    this.onRemove,
    this.onOpen,
    super.key,
  });

  static const double _iconSide = 36;
  static const double _noteWidth = 180;

  final String title;
  final bool isLive;
  final ProjectableContent content;
  final Fragment? fragment;
  final bool canProject;
  final bool hasLiveButton;
  final Widget? leading;
  final String? subtitle;
  final String? note;
  final VoidCallback? onEdit;
  final VoidCallback? onRemove;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => LiveFrame(
    isLive: isLive,
    onTap: onOpen,
    child: Padding(
      padding: const EdgeInsets.only(left: 14, right: 4),
      child: Row(
        spacing: Spacing.small,
        children: [
          ?leading,
          Expanded(child: _titles(context)),
          if (isLive)
            const LiveLabel()
          else if (note case final note?)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _noteWidth),
              child: Text(
                note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _mutedStyle(context),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canProject)
                PlayControl(
                  content: content,
                  fragment: fragment,
                  stopsWhenLive: true,
                  label: 'Proyectar',
                  builder: (context, action) => _button(
                    context,
                    action.icon,
                    action.label,
                    action.onPressed,
                    isOn: hasLiveButton && isLive,
                  ),
                ),
              if (canProject)
                ProjectToButton(content: content, fragment: fragment),
              if (onEdit case final onEdit?)
                _button(context, LineIcons.pencil, 'Corregir', onEdit),
              if (onRemove case final onRemove?)
                _button(
                  context,
                  LineIcons.close,
                  'Quitar del servicio',
                  onRemove,
                ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _titles(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Spacing.small),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        if (subtitle case final subtitle?)
          Text(subtitle, style: _mutedStyle(context)),
      ],
    ),
  );

  TextStyle _mutedStyle(BuildContext context) =>
      TextStyle(fontSize: 13, color: context.palette.mutedText);

  Widget _button(
    BuildContext context,
    LineIcons icon,
    String tooltip,
    VoidCallback onPressed, {
    bool isOn = false,
  }) => SizedBox.square(
    dimension: Spacing.tallControlHeight,
    child: IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(_iconSide),
        minimumSize: const Size.square(_iconSide),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
        foregroundColor: isOn
            ? context.palette.positive
            : context.palette.mutedText,
      ),
      icon: LineIcon(icon, size: 18),
      onPressed: onPressed,
    ),
  );
}
