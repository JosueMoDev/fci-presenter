import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/skipped_by_tab.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/widgets/picture_thumbnail.dart';

class PictureTile extends StatelessWidget {
  const new({
    required this.number,
    required this.fragment,
    required this.isLive,
    required this.onProject,
    this.actions,
    super.key,
  });

  final int number;
  final Fragment fragment;
  final bool isLive;
  final VoidCallback onProject;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      border: Border.all(
        width: isLive ? 2 : 1,
        color: isLive ? context.palette.positive : context.palette.border,
      ),
    ),
    child: Material(
      color: context.palette.raised,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              button: true,
              selected: isLive,
              label: '$number, ${fragment.text}${isLive ? ', en vivo' : ''}',
              onTap: onProject,
              excludeSemantics: true,
              child: SkippedByTab(
                builder: (focusNode) => InkWell(
                  focusNode: focusNode,
                  canRequestFocus: false,
                  onTap: onProject,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (fragment.picture case final picture?)
                        PictureThumbnail(picture: picture),
                      Expanded(child: _label(context)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ?actions,
        ],
      ),
    ),
  );

  Widget _label(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      spacing: Spacing.small,
      children: [
        Text('$number', style: const TextStyle(fontWeight: FontWeight.w600)),
        Expanded(
          child: Text(
            fragment.picture?.page == null ? fragment.text : '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: context.palette.mutedText),
          ),
        ),
        if (isLive)
          LineIcon(LineIcons.live, size: 18, color: context.palette.positive),
      ],
    ),
  );
}

class PictureActions extends StatelessWidget {
  const new({
    required this.onMoveBefore,
    required this.onMoveAfter,
    required this.onRemove,
    super.key,
  });

  final VoidCallback? onMoveBefore;
  final VoidCallback? onMoveAfter;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Spacing.tallControlHeight,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _button(LineIcons.left, 'Mover antes', onMoveBefore),
        _button(LineIcons.right, 'Mover después', onMoveAfter),
        _button(
          LineIcons.close,
          onRemove == null ? 'Está en vivo' : 'Quitar imagen',
          onRemove,
        ),
      ],
    ),
  );

  Widget _button(LineIcons icon, String tooltip, VoidCallback? onPressed) =>
      IconButton(
        tooltip: tooltip,
        icon: LineIcon(icon, size: 18),
        onPressed: onPressed,
      );
}
