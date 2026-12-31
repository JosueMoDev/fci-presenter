import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/focus_area.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/spacing.dart';

class FocusRing extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<FocusRing> createState() => FocusRingState();
}

class FocusRingState extends State<FocusRing> {
  final area = ValueNotifier<Rect?>(null);
  bool _isUsingKeyboard = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
    WidgetsBinding.instance.addPostFrameCallback(_follow);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _useKeyboard(isUsed: false),
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _RingPainter(area, context.palette.focus),
            ),
          ),
        ),
      ],
    ),
  );

  bool _onKeyEvent(KeyEvent event) {
    final isWriting =
        KeyboardState.focusedField != null &&
        event.logicalKey != LogicalKeyboardKey.tab;
    if (event is KeyDownEvent && !isWriting) _useKeyboard(isUsed: true);
    return false;
  }

  void _useKeyboard({required bool isUsed}) {
    _isUsingKeyboard = isUsed;
    _update();
  }

  void _follow(Duration _) {
    if (!mounted) return;
    _update();
    WidgetsBinding.instance.addPostFrameCallback(_follow);
  }

  void _update() => area.value = _isUsingKeyboard
      ? focusAreaIn(context.findRenderObject())
      : null;
}

class _RingPainter extends CustomPainter {
  const new(this.area, this.color) : super(repaint: area);

  static const double _width = 3;
  static const double _gap = 2;

  final ValueNotifier<Rect?> area;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final target = area.value;
    if (target == null) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        target.inflate(_gap),
        const Radius.circular(Spacing.controlRadius + _gap),
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _width,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.area != area;
}
