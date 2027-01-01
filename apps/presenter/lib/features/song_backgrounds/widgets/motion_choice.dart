import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/song_backgrounds/widgets/motion_card.dart';

class MotionChoice extends ConsumerStatefulWidget {
  const new({
    required this.motion,
    required this.tempo,
    required this.onMotion,
    required this.onTempo,
    this.imageName,
    super.key,
  });

  final BackgroundMotion? motion;
  final Tempo tempo;
  final ValueChanged<BackgroundMotion> onMotion;
  final ValueChanged<Tempo> onTempo;
  final String? imageName;

  @override
  ConsumerState<MotionChoice> createState() => _MotionChoiceState();
}

class _MotionChoiceState extends ConsumerState<MotionChoice> {
  static const _columns = 2;

  TapTempo _taps = const TapTempo();

  DateTime get _now => ref.read(clockTimeProvider)();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      for (
        var start = 0;
        start < BackgroundMotion.values.length;
        start += _columns
      )
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.medium,
            children: [
              for (final motion
                  in BackgroundMotion.values.skip(start).take(_columns))
                Expanded(
                  child: MotionCard(
                    key: ValueKey('motion-${motion.name}'),
                    motion: motion,
                    tempo: widget.tempo,
                    imageName: widget.imageName,
                    isSelected: motion == widget.motion,
                    onTap: () => widget.onMotion(motion),
                  ),
                ),
            ],
          ),
        ),
      Wrap(
        spacing: Spacing.small,
        runSpacing: Spacing.small,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Tooltip(
            message: 'Pulsa cuatro veces o más al compás de la música',
            child: OutlinedButton(
              key: const ValueKey('rhythm-tap'),
              onPressed: _tap,
              child: const Text('Ritmo'),
            ),
          ),
          OutlinedButton(
            key: const ValueKey('rhythm-calm'),
            onPressed: _calm,
            child: const Text('Tranquilo'),
          ),
          Semantics(liveRegion: true, child: Text(_rhythm)),
        ],
      ),
    ],
  );

  String get _rhythm {
    final count = _taps.count;
    if (count > 0 && count < TapTempo.minTaps) {
      return '$count de ${TapTempo.minTaps}';
    }
    return widget.tempo.isCalm
        ? 'Ritmo tranquilo'
        : '${widget.tempo.beatsPerMinute.round()} pulsos por minuto';
  }

  void _tap() {
    final now = _now;
    final taps = _taps.tap(now);
    if (identical(taps, _taps)) return;
    setState(() => _taps = taps);
    if (taps.beatsPerMinute case final beatsPerMinute?) {
      widget.onTempo(widget.tempo.following(beatsPerMinute, now));
    }
  }

  void _calm() {
    setState(() => _taps = const TapTempo());
    widget.onTempo(widget.tempo.calmed(_now));
  }
}
