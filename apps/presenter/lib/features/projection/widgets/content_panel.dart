import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_count_label.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/widgets/fragment_list.dart';

class ContentPanel extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(openContentProvider);
    if (content == null) return const SizedBox.shrink();

    return PanelCard(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.small,
          children: [
            Overline(
              'Contenido abierto · ${lineCountLabel(content.fragments.length)}',
            ),
            Text(content.title, style: Theme.of(context).textTheme.titleLarge),
            const FragmentList(),
          ],
        ),
      ),
    );
  }
}
