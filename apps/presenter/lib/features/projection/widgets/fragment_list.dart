import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/skipped_by_tab.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';

class FragmentList extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(openContentProvider);
    if (content == null) return const SizedBox.shrink();

    final projection = ref.watch(projectionProvider);
    final isLiveContent = projection.liveContent?.origin == content.origin;

    return Column(
      spacing: Spacing.small,
      children: [
        for (final (index, fragment) in content.fragments.indexed)
          _FragmentTile(
            key: ValueKey('fragment-$index'),
            number: index + 1,
            text: fragment.text,
            isLive: isLiveContent && projection.liveFragment == fragment,
            onTap: () => ref
                .read(projectionProvider.notifier)
                .project(content, fragment),
          ),
      ],
    );
  }
}

class _FragmentTile extends StatelessWidget {
  const new({
    required this.number,
    required this.text,
    required this.isLive,
    required this.onTap,
    super.key,
  });

  final int number;
  final String text;
  final bool isLive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SkippedByTab(
    builder: (focusNode) => ListTile(
      focusNode: focusNode,
      key: ValueKey('line-$number'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        side: BorderSide(
          color: isLive ? context.palette.accent : context.palette.border,
        ),
      ),
      tileColor: context.palette.background,
      selected: isLive,
      selectedColor: context.palette.text,
      selectedTileColor: context.palette.accentSurface,
      leading: Text('$number'),
      title: Text(text),
      trailing: isLive
          ? LineIcon(LineIcons.live, color: context.palette.accent)
          : null,
      onTap: onTap,
    ),
  );
}
