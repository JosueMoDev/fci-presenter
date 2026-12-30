import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

void paintOperatorWindow(Brightness brightness) =>
    MultiViewDesktop.main.setBrightness(brightness);

class WindowBrightness extends StatefulWidget {
  const new({
    required this.brightness,
    required this.child,
    this.paint = paintOperatorWindow,
    super.key,
  });

  final Brightness brightness;
  final Widget child;
  final ValueChanged<Brightness> paint;

  @override
  State<WindowBrightness> createState() => _WindowBrightnessState();
}

class _WindowBrightnessState extends State<WindowBrightness> {
  @override
  void initState() {
    super.initState();
    widget.paint(widget.brightness);
  }

  @override
  void didUpdateWidget(WindowBrightness old) {
    super.didUpdateWidget(old);
    if (old.brightness != widget.brightness) widget.paint(widget.brightness);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
