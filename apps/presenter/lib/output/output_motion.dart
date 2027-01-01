import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/output/motions/motion_painter.dart';
import 'package:presenter/output/motions/motion_palette.dart';
import 'package:presenter/output/motions/motion_scene.dart';
import 'package:presenter/output/motions/motion_style.dart';

class OutputMotion extends StatefulWidget {
  const new({
    required this.motion,
    required this.tempo,
    this.style = OutputBackgroundStyle.purple,
    this.isOverImage = false,
    this.isAnimated = true,
    this.now = DateTime.now,
    super.key,
  });

  static const double stillBeat = 3.18;
  static const settleDuration = Duration(milliseconds: 600);
  static const fadeDuration = Duration(milliseconds: 1500);

  final BackgroundMotion motion;
  final Tempo tempo;
  final OutputBackgroundStyle style;
  final bool isOverImage;
  final bool isAnimated;
  final DateTime Function() now;

  @override
  State<OutputMotion> createState() => _OutputMotionState();
}

class _OutputMotionState extends State<OutputMotion>
    with SingleTickerProviderStateMixin {
  late final _moment = ValueNotifier<MotionMoment>(_still);
  late final Ticker _ticker = createTicker(_move);
  late MotionPalette _oldPalette = MotionPalette.of(widget.style);
  late MotionPalette _palette = _oldPalette;
  MotionScene? _leaving;
  Duration _elapsed = Duration.zero;
  Duration _fadeStart = Duration.zero;
  double _firstBeat = 0;
  double _correction = 0;
  bool _isMoving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(OutputMotion old) {
    super.didUpdateWidget(old);
    if (old.style != widget.style || old.motion != widget.motion) {
      _change(old.motion);
    }
    if (_isMoving && old.tempo != widget.tempo) {
      _start(from: _moment.value.beat);
    }
    _follow();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _moment.dispose();
    super.dispose();
  }

  void _follow() {
    final reducesMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final moves = widget.isAnimated && !reducesMotion;
    if (moves == _isMoving) return;
    _isMoving = moves;
    if (moves) return _start();
    _ticker.stop();
    _leaving = null;
    _moment.value = _still;
  }

  MotionMoment get _still =>
      (beat: OutputMotion.stillBeat, palette: _palette, leaving: null, fade: 1);

  void _start({double? from}) {
    _ticker.stop();
    _fadeStart -= _elapsed;
    _elapsed = Duration.zero;
    _firstBeat = widget.tempo.beatAt(widget.now());
    _correction = from == null ? 0 : from - _firstBeat;
    _ticker.start();
  }

  void _change(BackgroundMotion before) {
    _palette = MotionPalette.of(widget.style);
    if (!_isMoving) {
      _moment.value = _still;
      return;
    }
    final shown = _moment.value;
    _oldPalette = shown.palette;
    _fadeStart = _elapsed;
    _leaving = before == widget.motion ? null : before.scene;
    _moment.value = (
      beat: shown.beat,
      palette: _oldPalette,
      leaving: _leaving,
      fade: 0,
    );
  }

  void _move(Duration elapsed) {
    _elapsed = elapsed;
    final remaining = 1 - _progress(elapsed, OutputMotion.settleDuration);
    final fade = _progress(elapsed - _fadeStart, OutputMotion.fadeDuration);
    _moment.value = (
      beat:
          _firstBeat + widget.tempo.beatsIn(elapsed) + _correction * remaining,
      palette: fade == 1 ? _palette : _oldPalette.towards(_palette, fade),
      leaving: fade == 1 ? null : _leaving,
      fade: fade,
    );
  }

  double _progress(Duration elapsed, Duration total) => Curves.easeInOut
      .transform((elapsed.inMicroseconds / total.inMicroseconds).clamp(0, 1));

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: MotionPainter(
        scene: widget.motion.scene,
        moment: _moment,
        isOverImage: widget.isOverImage,
      ),
    ),
  );
}
