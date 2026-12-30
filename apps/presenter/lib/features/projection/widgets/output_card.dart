import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/filled_wrap.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/widgets/connection_icon.dart';
import 'package:presenter/features/projection/widgets/image_shade_button.dart';
import 'package:presenter/features/projection/widgets/output_stage.dart';
import 'package:presenter/features/projection/widgets/output_status.dart';
import 'package:presenter/features/projection/widgets/output_toggle.dart';
import 'package:presenter/features/projection/widgets/text_size_button.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

class OutputCard extends ConsumerWidget {
  new({required this.output, required this.isProjecting})
    : super(key: ValueKey('output-card-${output.id}'));

  static const double _radius = 18;
  static const double _padding = 18;
  static const double _factHeight = 20;
  static const double _projectingBorderWidth = 2;

  final Output output;
  final bool isProjecting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasImage = ref.watch(
      backgroundImageProvider.select((chosen) => chosen?.image != null),
    );
    final radius = BorderRadius.circular(_radius);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isProjecting ? context.palette.accent : context.palette.border,
          width: isProjecting ? _projectingBorderWidth : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: context.palette.raised,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutputStage(
                key: ValueKey('output-stage-${output.id}'),
                output: output,
                isProjecting: isProjecting,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(_padding),
                  child: _details(context, hasImage: hasImage),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fact(String label, Widget value, TextStyle labelStyle) => SizedBox(
    height: _factHeight,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        value,
      ],
    ),
  );

  Widget _details(BuildContext context, {required bool hasImage}) {
    final muted = TextStyle(
      color: context.palette.mutedText,
      fontSize: 13,
      letterSpacing: 0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: Spacing.small,
          children: [
            Expanded(
              child: Tooltip(
                message: output.name,
                child: Text(
                  output.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
            OutputStatus(
              key: ValueKey('output-status-${output.id}'),
              isProjecting: isProjecting,
            ),
          ],
        ),
        if (output.brand case final brand?) Text(brand, style: muted),
        const SizedBox(height: Spacing.medium),
        const Divider(),
        const SizedBox(height: Spacing.medium),
        _fact(
          'Resolución',
          Text(
            '${output.width} × ${output.height} px',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
          muted,
        ),
        if (output.connection case final connection?) ...[
          const SizedBox(height: Spacing.small),
          _fact('Conexión', ConnectionIcon(connection), muted),
        ],
        const SizedBox(height: Spacing.medium),
        const Spacer(),
        FilledWrap(
          spacing: Spacing.small,
          children: [
            OutputToggle(output: output),
            TextSizeButton(output: output),
            if (hasImage) ImageShadeButton(output: output),
          ],
        ),
      ],
    );
  }
}
