import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/version_buttons.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/workspace/workspace_notifier.dart';

class ChapterHeader extends ConsumerWidget {
  const new({super.key});

  static const double _progressHeight = 2;
  static const _clicks = 'Clic proyecta · doble clic agrega al servicio';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      bibleProvider.select((state) => state.isLoading),
    );
    final isInBible = ref.watch(
      workspaceProvider.select(
        (workspace) => workspace.section == LibrarySection.bible,
      ),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.medium,
            vertical: Spacing.small,
          ),
          child: Row(
            spacing: Spacing.medium,
            children: [
              const Flexible(flex: 3, child: VersionButtons()),
              Expanded(
                flex: 2,
                child: Text(
                  isInBible ? '$_clicks\n⌥ ← → cambia de versión' : _clicks,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.palette.mutedText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: _progressHeight,
          child: isLoading ? const LinearProgressIndicator() : null,
        ),
        const Divider(),
      ],
    );
  }
}
