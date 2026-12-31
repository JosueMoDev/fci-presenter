import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/help/keyboard_help.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class SectionTabs extends ConsumerWidget {
  const new({required this.focusNodes, super.key});

  static const double _minWidthWithIcons = 900;

  final Map<LibrarySection, FocusNode> focusNodes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(
      workspaceProvider.select((workspace) => workspace.section),
    );
    final serviceCount = ref.watch(
      servicePlanProvider.select((service) => service.items.length),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.border)),
      ),
      child: LayoutBuilder(
        builder: (_, constraints) => Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  for (final section in LibrarySection.values)
                    Flexible(
                      child: _Tab(
                        section: section,
                        focusNode: focusNodes[section],
                        isSelected: section == current,
                        hasIcon: constraints.maxWidth >= _minWidthWithIcons,
                        count: section == LibrarySection.service
                            ? serviceCount
                            : 0,
                        onTap: () =>
                            _show(ref, section, isCurrent: section == current),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Teclas',
              onPressed: () => unawaited(showKeyboardHelp(context, current)),
              icon: Text(
                '?',
                style: TextStyle(
                  color: context.palette.mutedText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _show(WidgetRef ref, LibrarySection section, {required bool isCurrent}) {
    final workspace = ref.read(workspaceProvider.notifier);
    if (!isCurrent) {
      workspace.show(section);
    } else if (section != LibrarySection.bible) {
      workspace.close();
    }
  }
}

class _Tab extends StatelessWidget {
  new({
    required this.section,
    required this.focusNode,
    required this.isSelected,
    required this.hasIcon,
    required this.count,
    required this.onTap,
  }) : super(key: ValueKey('section-${section.name}'));

  final LibrarySection section;
  final FocusNode? focusNode;
  final bool isSelected;
  final bool hasIcon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? context.palette.accent
        : context.palette.mutedText;
    return InkWell(
      focusNode: focusNode,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Spacing.medium),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: isSelected ? context.palette.accent : Colors.transparent,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Spacing.small,
          children: [
            if (hasIcon) LineIcon(section.icon, size: 20, color: color),
            Flexible(
              child: Text(
                section.label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color),
              ),
            ),
            if (count > 0)
              Badge(
                key: const ValueKey('service-count'),
                backgroundColor: context.palette.accentSurface,
                textColor: context.palette.accent,
                label: Text('$count'),
              ),
          ],
        ),
      ),
    );
  }
}
