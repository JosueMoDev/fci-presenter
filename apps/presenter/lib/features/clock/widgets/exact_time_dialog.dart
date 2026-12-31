import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/number_wheel.dart';
import 'package:presenter/design_system/spacing.dart';

Future<int?> askExactTime(BuildContext context, {required int seconds}) =>
    showDialog<int>(
      context: context,
      builder: (_) => ExactTimeDialog(seconds: seconds),
    );

class ExactTimeDialog extends StatefulWidget {
  const new({required this.seconds}) : super(key: const ValueKey('exact-time'));

  final int seconds;

  @override
  State<ExactTimeDialog> createState() => _ExactTimeDialogState();
}

class _ExactTimeDialogState extends State<ExactTimeDialog> {
  static const double _width = 400;

  late int _hours = widget.seconds ~/ Duration.secondsPerHour;
  late int _minutes =
      widget.seconds ~/ Duration.secondsPerMinute % Duration.minutesPerHour;
  late int _seconds = widget.seconds % Duration.secondsPerMinute;

  int get _total =>
      _hours * Duration.secondsPerHour +
      _minutes * Duration.secondsPerMinute +
      _seconds;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: context.palette.panel,
    title: const Text('Tiempo exacto'),
    content: SizedBox(
      width: _width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.medium,
        children: [
          Text(
            'Gira cada rueda o escribe el número.',
            style: TextStyle(color: context.palette.mutedText),
          ),
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _onKeyEvent(event),
            child: _wheels(context),
          ),
        ],
      ),
    ),
    actions: [
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _total == 0 ? null : _confirm,
        child: const Text('Listo'),
      ),
    ],
  );

  Widget _wheels(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Container(
        height: NumberWheel.rowHeight,
        decoration: BoxDecoration(
          color: context.palette.raised,
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
        ),
      ),
      Row(
        children: [
          _wheel(
            'hours',
            'Horas',
            'h',
            _hours,
            Duration.hoursPerDay,
            (hours) => _hours = hours,
          ),
          _wheel(
            'minutes',
            'Minutos',
            'min',
            _minutes,
            Duration.minutesPerHour,
            (minutes) => _minutes = minutes,
          ),
          _wheel(
            'seconds',
            'Segundos',
            'seg',
            _seconds,
            Duration.secondsPerMinute,
            (seconds) => _seconds = seconds,
          ),
        ],
      ),
    ],
  );

  Widget _wheel(
    String key,
    String label,
    String unit,
    int value,
    int count,
    ValueChanged<int> onChanged,
  ) => Expanded(
    child: NumberWheel(
      key: ValueKey('wheel-$key'),
      label: label,
      unit: unit,
      value: value,
      count: count,
      autofocus: key == 'minutes',
      onChanged: (value) => setState(() => onChanged(value)),
    ),
  );

  KeyEventResult _onKeyEvent(KeyEvent event) {
    final isEnter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!isEnter || !KeyboardState.hasNoModifier) return KeyEventResult.ignored;
    if (event is KeyDownEvent && _total > 0) _confirm();
    return KeyEventResult.handled;
  }

  void _confirm() =>
      Navigator.of(context)
          .pop(_total.clamp(ServiceClock.minSeconds, ServiceClock.maxSeconds));
}
