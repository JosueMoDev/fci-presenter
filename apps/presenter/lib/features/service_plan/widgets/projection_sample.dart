import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/song_backgrounds/shown_background.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_view.dart';

class ProjectionSample extends ConsumerWidget {
  const new({
    required this.content,
    this.fragment,
    this.radius = Spacing.controlRadius,
    super.key,
  });

  final ProjectableContent content;
  final Fragment? fragment;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(
      shownBackgroundProvider(
        content.origin.module == Song.module ? content.origin.id : null,
      ),
    );
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: OutputView(
          state: ProjectionState(
            liveContent: content,
            liveFragment: fragment ?? content.fragments.first,
          ),
          background: ref.watch(outputBackgroundProvider),
          motion: shown.motion,
          image: shown.image,
          theme: ref.watch(
            settingsProvider.select((settings) => settings.theme),
          ),
          isAnimated: false,
        ),
      ),
    );
  }
}
