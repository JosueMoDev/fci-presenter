import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_view.dart';

class ThemeSample extends ConsumerWidget {
  const new({required this.theme, super.key});

  static const double _height = 190;
  static const double _aspectRatio = 16 / 9;
  static const _verse = ProjectionState(
    liveFragment: Fragment(
      id: 'sample',
      text:
          'Porque de tal manera amó Dios al mundo, que ha dado á su Hijo '
          'unigénito, para que todo aquel que en él cree, no se pierda, mas '
          'tenga vida eterna.',
      citation: 'Juan 3:16 · RVR1909',
    ),
  );

  final ProjectionTheme theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox(
    height: _height,
    child: Align(
      alignment: Alignment.centerLeft,
      child: AspectRatio(
        aspectRatio: _aspectRatio,
        child: OutputView(
          state: _verse,
          background: ref.watch(outputBackgroundProvider),
          image: ref.watch(backgroundImageProvider)?.image,
          theme: theme,
        ),
      ),
    ),
  );
}
