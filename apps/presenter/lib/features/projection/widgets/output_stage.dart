import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/widgets/device_drawing.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_view.dart';

class OutputStage extends StatelessWidget {
  const new({required this.output, required this.isProjecting, super.key});

  static const double _height = 216;

  final Output output;
  final bool isProjecting;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _height,
    child: ColoredBox(
      color: isProjecting
          ? context.palette.accentSurface
          : context.palette.background,
      child: Center(
        child: DeviceDrawing(
          device: output.device,
          aspectRatio: output.width / output.height,
          child: isProjecting
              ? _LiveScreen(outputId: output.id)
              : const _IdleScreen(),
        ),
      ),
    ),
  );
}

class _LiveScreen extends ConsumerWidget {
  const new({required this.outputId});

  final String outputId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => OutputView(
    isAnimated: !MediaQuery.disableAnimationsOf(context),
    state: ref.watch(projectionProvider),
    background: ref.watch(outputBackgroundProvider),
    image: ref.watch(backgroundImageProvider)?.image,
    theme: ref.watch(settingsProvider.select((settings) => settings.theme)),
    textSize: ref.watch(
      settingsProvider.select((settings) => settings.textSizeOf(outputId)),
    ),
    imageShade: ref.watch(
      settingsProvider.select((settings) => settings.imageShadeOf(outputId)),
    ),
  );
}

class _IdleScreen extends StatelessWidget {
  const new();

  static const _screenColor = Color(0xFF20242C);
  static const _textColor = Color(0xFFA3A8B3);

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: _screenColor,
    child: Center(
      child: Text(
        'Sin proyectar',
        style: TextStyle(color: _textColor, fontSize: 13, letterSpacing: 0),
      ),
    ),
  );
}
