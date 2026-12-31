import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/clock/widgets/clock_ruler_painter.dart';

class ClockRuler extends StatefulWidget {
  const new({required this.seconds, required this.onChoose, super.key});

  static const double _height = 64;
  static const double _inset = 10;

  final int seconds;
  final ValueChanged<int>? onChoose;

  @override
  State<ClockRuler> createState() => _ClockRulerState();
}

class _ClockRulerState extends State<ClockRuler> {
  bool _isFocused = false;
  bool _isDragging = false;
  double _dragged = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final max = ServiceClock.maxMinutes.toDouble();
    final minutes = _isDragging
        ? _dragged
        : (widget.seconds / Duration.secondsPerMinute).clamp(0.0, max);
    return SizedBox(
      height: ClockRuler._height,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Spacing.small),
          border: Border.all(
            color: _isFocused ? palette.focus : Colors.transparent,
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ClockRuler._inset),
          child: CustomPaint(
            painter: ClockRulerPainter(
              minutes: minutes,
              active: palette.accent,
              muted: palette.accent.withValues(alpha: 0.35),
              labelStyle: DefaultTextStyle.of(context).style,
            ),
            child: _slider(minutes, max),
          ),
        ),
      ),
    );
  }

  Widget _slider(double minutes, double max) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (isFocused) => setState(() => _isFocused = isFocused),
    child: SliderTheme(
      data: SliderThemeData(
        activeTrackColor: Colors.transparent,
        inactiveTrackColor: Colors.transparent,
        disabledActiveTrackColor: Colors.transparent,
        disabledInactiveTrackColor: Colors.transparent,
        tickMarkShape: SliderTickMarkShape.noTickMark,
        thumbShape: SliderComponentShape.noThumb,
        overlayShape: SliderComponentShape.noOverlay,
        showValueIndicator: ShowValueIndicator.never,
        padding: EdgeInsets.zero,
      ),
      child: Slider(
        key: const ValueKey('clock-minutes'),
        max: max,
        divisions: ServiceClock.maxMinutes,
        value: minutes.roundToDouble(),
        semanticFormatterCallback: (value) => switch (value.round()) {
          1 => '1 minuto',
          final minutes => '$minutes minutos',
        },
        onChangeStart: (value) {
          _dragged = value.clamp(ServiceClock.minMinutes.toDouble(), max);
          _isDragging = true;
        },
        onChanged: widget.onChoose == null ? null : _move,
        onChangeEnd: (value) {
          setState(() => _isDragging = false);
          _choose(value);
        },
      ),
    ),
  );

  void _move(double value) => _isDragging
      ? setState(
          () => _dragged = value < ServiceClock.minMinutes
              ? ServiceClock.minMinutes.toDouble()
              : value,
        )
      : _choose(value);

  void _choose(double value) => widget.onChoose?.call(
    value.round().clamp(ServiceClock.minMinutes, ServiceClock.maxMinutes),
  );
}
