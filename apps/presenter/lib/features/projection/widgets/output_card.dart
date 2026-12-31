import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/filled_wrap.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/widgets/apart_notice.dart';
import 'package:presenter/features/projection/widgets/connection_icon.dart';
import 'package:presenter/features/projection/widgets/device_icon.dart';
import 'package:presenter/features/projection/widgets/image_shade_button.dart';
import 'package:presenter/features/projection/widgets/output_stage.dart';
import 'package:presenter/features/projection/widgets/output_status.dart';
import 'package:presenter/features/projection/widgets/output_toggle.dart';
import 'package:presenter/features/projection/widgets/release_button.dart';
import 'package:presenter/features/projection/widgets/text_size_button.dart';
import 'package:presenter/features/themes/background_image_notifier.dart';

class OutputCard extends ConsumerWidget {
  new({required this.output, required this.isProjecting})
    : super(key: ValueKey('output-card-${output.id}'));

  static const double _radius = 16;
  static const double _gap = 12;
  static const double _factHeight = 20;
  static const double _projectingBorderWidth = 2;
  static const _nameStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const _factStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );

  final Output output;
  final bool isProjecting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasImage = ref.watch(
      backgroundImageProvider.select((chosen) => chosen?.image != null),
    );
    final apart = ref.watch(
      apartOutputsProvider.select((apart) => apart[output.id]?.projection),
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
                  padding: const EdgeInsets.all(Spacing.medium),
                  child: _details(context, apart, hasImage: hasImage),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(
    BuildContext context,
    ProjectionState? apart, {
    required bool hasImage,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(),
      const SizedBox(height: _gap),
      const Divider(),
      const SizedBox(height: _gap),
      _fact(
        context,
        'Resolución',
        Text('${output.width} × ${output.height} px', style: _factStyle),
      ),
      if (output.connection case final connection?) ...[
        const SizedBox(height: Spacing.small / 2),
        _fact(
          context,
          'Conexión',
          ConnectionIcon(connection, style: _factStyle),
        ),
      ],
      const SizedBox(height: _gap),
      if (apart != null) ...[
        ApartNotice(output: output, projection: apart),
        const SizedBox(height: _gap),
      ],
      const Spacer(),
      FilledWrap(
        spacing: Spacing.small,
        isFirstWider: true,
        children: [
          OutputToggle(output: output, isCompact: apart != null),
          Row(
            spacing: Spacing.small,
            children: [
              Expanded(
                child: TextSizeButton(output: output, isCompact: apart != null),
              ),
              if (hasImage) Expanded(child: ImageShadeButton(output: output)),
              if (apart != null) Expanded(child: ReleaseButton(output: output)),
            ],
          ),
        ],
      ),
    ],
  );

  Widget _heading() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _gap,
    children: [
      DeviceIcon(output: output, isProjecting: isProjecting),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tooltip(
              message: [output.name, ?output.brand].join(' · '),
              child: Text(output.name, style: _nameStyle),
            ),
            OutputStatus(
              key: ValueKey('output-status-${output.id}'),
              isProjecting: isProjecting,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _fact(BuildContext context, String label, Widget value) => SizedBox(
    height: _factHeight,
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.palette.mutedText,
              fontSize: 13,
              letterSpacing: 0,
            ),
          ),
        ),
        value,
      ],
    ),
  );
}
