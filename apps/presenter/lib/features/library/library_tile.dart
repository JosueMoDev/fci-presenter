import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/skipped_by_tab.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/editor/delete_content.dart';
import 'package:presenter/features/library/library_actions.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class LibraryTile extends ConsumerWidget {
  const new({
    required this.content,
    required this.icon,
    required this.subtitle,
    required this.quickTooltip,
    this.quickFragment,
    super.key,
  });

  final ProjectableContent content;
  final LineIcons icon;
  final String subtitle;
  final String quickTooltip;
  final Fragment? quickFragment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLive = ref.watch(
      projectionProvider.select(
        (state) => state.liveContent?.origin == content.origin,
      ),
    );
    final quickFragment = this.quickFragment;

    return MarkFrame(
      id: content.origin,
      child: SkippedByTab(
        builder: (focusNode) => ListTile(
          focusNode: focusNode,
          horizontalTitleGap: Spacing.small,
          contentPadding: const EdgeInsets.only(left: Spacing.small),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Spacing.controlRadius),
            side: BorderSide(
              color: isLive ? context.palette.accent : Colors.transparent,
            ),
          ),
          selected: isLive,
          selectedColor: context.palette.text,
          selectedTileColor: context.palette.accentSurface,
          leading: LineIcon(icon, color: context.palette.accent),
          title: Text(
            content.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: subtitle.isEmpty
              ? null
              : Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (quickFragment != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: quickTooltip,
                  icon: const LineIcon(LineIcons.live, size: 20),
                  onPressed: () =>
                      openAndProject(context, content, quickFragment),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Borrar',
                color: context.palette.mutedText,
                icon: const LineIcon(LineIcons.trash, size: 20),
                onPressed: () => confirmAndDelete(context, content),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Agregar al servicio',
                icon: const LineIcon(LineIcons.add, size: 20),
                onPressed: () =>
                    ref.read(servicePlanProvider.notifier).add(content),
              ),
            ],
          ),
          onTap: () => ref.read(openContentProvider.notifier).open(content),
        ),
      ),
    );
  }
}
