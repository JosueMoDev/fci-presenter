import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/clock/project_clock.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/clock/widgets/alarm_button.dart';
import 'package:presenter/features/clock/widgets/clock_kind_selector.dart';
import 'package:presenter/features/clock/widgets/clock_ruler.dart';
import 'package:presenter/features/clock/widgets/exact_time_dialog.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/service_plan/project_to.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

class ClockCard extends ConsumerWidget {
  const new({this.isCompact = false, super.key});

  static const double _minWidthRunning = 620;
  static const double _minWidthIdle = 512;
  static const double _extraWidth = 56;
  static const double _timeSize = 32;

  final bool isCompact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:clock, :seconds, :isFinished) = ref.watch(serviceClockProvider);
    final timer = ref.watch(
      settingsProvider.select((settings) => settings.timerSeconds),
    );
    final shown = clock.isStarted ? seconds : idleSecondsOf(clock.kind, timer);
    final canChoose = !clock.isStarted && clock.kind == ClockKind.timer;
    final bar = ClockRuler(
      seconds: shown,
      onChoose: canChoose
          ? (minutes) => unawaited(
              ref.read(settingsProvider.notifier).chooseTimer(minutes),
            )
          : null,
    );
    final ruler = Row(
      spacing: Spacing.small,
      children: [
        Expanded(child: bar),
        AlarmButton(isEnabled: clock.kind == ClockKind.timer),
      ],
    );
    final canChooseOutputs = ref.watch(outputsProvider.select(canChooseOutput));
    return PanelCard(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Spacing.medium,
          vertical: isCompact ? Spacing.small : Spacing.medium,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final time = canChoose
                ? _timeButton(context, ref, shown)
                : _time(
                    context,
                    clock.kind,
                    shown,
                    isEnding:
                        clock.isStarted &&
                        ServiceClock.isEnding(clock.kind, shown),
                  );
            final controls = [
              ClockKindSelector(
                selected: clock.kind,
                labels: _labelsFor(
                  constraints.maxWidth,
                  isStarted: clock.isStarted,
                  hasMore: canChooseOutputs,
                ),
                onSelect: clock.isStarted
                    ? null
                    : ref.read(serviceClockProvider.notifier).choose,
              ),
              Expanded(
                child: isCompact
                    ? ruler
                    : Align(alignment: Alignment.centerRight, child: time),
              ),
              if (isCompact) time,
              ..._buttons(
                context,
                ref,
                clock,
                isFinished: isFinished,
                canChooseOutputs: canChooseOutputs,
              ),
            ];
            final row = Row(spacing: Spacing.small, children: controls);
            return isCompact
                ? row
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Spacing.small,
                    children: [ruler, row],
                  );
          },
        ),
      ),
    );
  }

  Widget _time(
    BuildContext context,
    ClockKind kind,
    int seconds, {
    bool isEnding = false,
  }) {
    final text = ServiceClock.textOf(seconds);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        key: const ValueKey('clock-time'),
        semanticsLabel: '${ServiceClock.contentOf(kind, seconds).title}, $text',
        maxLines: 1,
        style: TextStyle(
          fontSize: _timeSize,
          height: 1.2,
          fontWeight: FontWeight.w300,
          color: isEnding ? context.palette.danger : context.palette.accent,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  ClockLabels _labelsFor(
    double width, {
    required bool isStarted,
    required bool hasMore,
  }) {
    if (isCompact) return ClockLabels.none;
    final needed =
        (isStarted ? _minWidthRunning : _minWidthIdle) +
        (hasMore ? _extraWidth : 0);
    if (width >= needed) return ClockLabels.all;
    return isStarted ? ClockLabels.none : ClockLabels.selected;
  }

  Widget _timeButton(BuildContext context, WidgetRef ref, int seconds) =>
      Tooltip(
        message: 'Elegir el tiempo exacto',
        child: OutlinedButton(
          key: const ValueKey('exact-time-button'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, Spacing.tallControlHeight),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          onPressed: () => unawaited(_chooseExact(context, ref, seconds)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                LineIcon(
                  LineIcons.pencil,
                  size: 16,
                  color: context.palette.accent,
                ),
                _time(context, ClockKind.timer, seconds),
              ],
            ),
          ),
        ),
      );

  Future<void> _chooseExact(
    BuildContext context,
    WidgetRef ref,
    int seconds,
  ) async {
    final settings = ref.read(settingsProvider.notifier);
    final chosen = await askExactTime(context, seconds: seconds);
    if (chosen != null) await settings.chooseExactTimer(chosen);
  }

  List<Widget> _buttons(
    BuildContext context,
    WidgetRef ref,
    ServiceClock clock, {
    required bool isFinished,
    required bool canChooseOutputs,
  }) {
    final notifier = ref.read(serviceClockProvider.notifier);
    return [
      if (!clock.isStarted)
        _main(context, 'Iniciar', () => unawaited(projectClock(context)))
      else if (!isFinished)
        _main(context, clock.isRunning ? 'Pausar' : 'Seguir', notifier.toggle),
      if (clock.isStarted && canProjectClock(ref))
        _icon(
          LineIcons.play,
          'Proyectar el tiempo',
          () => unawaited(projectClock(context)),
        ),
      if (canChooseOutputs)
        _icon(
          LineIcons.screenPlay,
          'Proyectar el tiempo en…',
          () => unawaited(projectClockIn(context)),
        ),
      if (clock.isStarted)
        _icon(LineIcons.close, 'Terminar el tiempo', notifier.stop),
    ];
  }

  Widget _main(BuildContext context, String label, VoidCallback onPressed) =>
      OutlinedButton(
        key: const ValueKey('clock-main'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, Spacing.tallControlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          foregroundColor: context.palette.accent,
          side: BorderSide(color: context.palette.accent),
        ),
        onPressed: onPressed,
        child: Text(label),
      );

  Widget _icon(LineIcons icon, String label, VoidCallback onPressed) =>
      IconButton(
        tooltip: label,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: LineIcon(icon, size: 20),
      );
}
