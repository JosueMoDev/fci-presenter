import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/output/animations/animation_scene.dart';
import 'package:presenter/output/animations/animation_style.dart';

class OutputAnimation extends StatefulWidget {
  const new({
    required this.animation,
    this.isAnimated = true,
    this.startsFull = false,
    this.zoom = 1,
    super.key,
  });

  final OccasionAnimation animation;
  final bool isAnimated;
  final bool startsFull;
  final double zoom;

  @override
  State<OutputAnimation> createState() => _OutputAnimationState();
}

class _OutputAnimationState extends State<OutputAnimation>
    with SingleTickerProviderStateMixin {
  static const double _fullAt = 30;

  final _seconds = ValueNotifier<double>(0);
  late AnimationScene _scene = widget.animation.createScene();
  late final Ticker _ticker = createTicker(
    (elapsed) => _seconds.value =
        _first + elapsed.inMicroseconds / Duration.microsecondsPerSecond,
  );

  double get _first => widget.startsFull || !widget.isAnimated ? _fullAt : 0;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(OutputAnimation old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _scene = widget.animation.createScene();
    }
    if (old.isAnimated != widget.isAnimated) _follow();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _follow() {
    _ticker.stop();
    _seconds.value = _first;
    if (widget.isAnimated) _ticker.start();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ScenePainter(_scene, _seconds, widget.zoom),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  new(this.scene, this.seconds, this.zoom) : super(repaint: seconds);

  final AnimationScene scene;
  final ValueNotifier<double> seconds;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final area = size * zoom;
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - area.width) / 2,
        (size.height - area.height) / 2,
      );
    scene.paint(canvas, area, seconds.value);
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene || old.seconds != seconds || old.zoom != zoom;
}
