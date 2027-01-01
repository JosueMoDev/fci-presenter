import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/filled_wrap.dart';
import 'package:presenter/design_system/fitted_height.dart';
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
import 'package:presenter/features/song_backgrounds/shown_background.dart';

class OutputCard extends ConsumerWidget {
  new({required this.output, required this.isProjecting, required this.isWide})
    : super(key: ValueKey('output-card-${output.id}'));

  static const double minWideWidth = 480;
  static const double _radius = 16;
  static const double _padding = 12;
  static const double _leastStageHeight = 72;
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
  final bool isWide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasImage = ref.watch(hasBackgroundImageProvider);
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
          child: isWide
              ? _sideBySide(context, apart, hasImage: hasImage)
              : _stacked(context, apart, hasImage: hasImage),
        ),
      ),
    );
  }

  Widget _sideBySide(
    BuildContext context,
    ProjectionState? apart, {
    required bool hasImage,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_padding, _padding, 0, _padding),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Spacing.small),
              child: _stage(),
            ),
          ),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _facts(context, apart),
              _buttons(apart, hasImage: hasImage),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _stacked(
    BuildContext context,
    ProjectionState? apart, {
    required bool hasImage,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: _stage()),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                _padding,
                _padding,
                _padding,
                0,
              ),
              child: _facts(context, apart),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
        child: _buttons(apart, hasImage: hasImage),
      ),
    ],
  );

  Widget _stage() => ShrinkableHeight(
    least: _leastStageHeight,
    child: OutputStage(
      key: ValueKey('output-stage-${output.id}'),
      output: output,
      isProjecting: isProjecting,
    ),
  );

  Widget _facts(BuildContext context, ProjectionState? apart) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      _heading(),
      const SizedBox(height: Spacing.small),
      const Divider(),
      const SizedBox(height: Spacing.small),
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
      const SizedBox(height: Spacing.small),
      if (apart != null) ...[
        ApartNotice(output: output, projection: apart),
        const SizedBox(height: Spacing.small),
      ],
    ],
  );

  Widget _buttons(ProjectionState? apart, {required bool hasImage}) =>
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
