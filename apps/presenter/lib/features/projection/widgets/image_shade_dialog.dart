import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/widgets/output_sample.dart';
import 'package:presenter/features/projection/widgets/output_slider_dialog.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

Future<ImageShade?> askImageShade(
  BuildContext context, {
  required Output output,
  required ImageShade current,
}) async {
  final index = await showDialog<int>(
    context: context,
    builder: (_) => ImageShadeDialog(output: output, current: current),
  );
  return index == null ? null : ImageShade.values[index];
}

class ImageShadeDialog extends ConsumerWidget {
  const new({required this.output, required this.current, super.key});

  static const _warning = 'Con una imagen clara, el texto puede leerse peor';

  final Output output;
  final ImageShade current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      backgroundImageProvider.select((chosen) => chosen?.image != null),
      (_, hasImage) {
        if (hasImage || ModalRoute.of(context)?.isCurrent != true) return;
        Navigator.of(context).pop();
      },
    );
    return OutputSliderDialog(
      title: 'Degradado de la imagen',
      output: output,
      percents: [for (final shade in ImageShade.values) shade.percent],
      current: current.index,
      initial: ImageShade.full.index,
      sampleOf: (index) =>
          OutputSample(output: output, imageShade: ImageShade.values[index]),
      lowEnd: LineIcon(LineIcons.transparent, color: context.palette.mutedText),
      highEnd: LineIcon(LineIcons.opaque, color: context.palette.text),
      noteOf: (index) => index == ImageShade.full.index ? null : _warning,
    );
  }
}
