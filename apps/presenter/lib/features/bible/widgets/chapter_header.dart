import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_colors.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/widgets/version_buttons.dart';

class ChapterHeader extends ConsumerWidget {
  const new({super.key});

  static const double _progressHeight = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      bibleProvider.select((state) => state.isLoading),
    );
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Spacing.medium,
            vertical: Spacing.small,
          ),
          child: Row(
            spacing: Spacing.medium,
            children: [
              Flexible(flex: 3, child: VersionButtons()),
              Expanded(
                flex: 2,
                child: Text(
                  'Clic proyecta · doble clic agrega al servicio',
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.mutedText, fontSize: 12),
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
