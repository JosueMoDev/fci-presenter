import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_backgrounds.dart';

class OutputBackground extends StatefulWidget {
  const new({
    this.style = OutputBackgroundStyle.purple,
    this.image,
    this.fadesImage = false,
    super.key,
  });

  static const fadeDuration = Duration(milliseconds: 1500);

  final OutputBackgroundStyle style;
  final ui.Image? image;
  final bool fadesImage;

  @override
  State<OutputBackground> createState() => _OutputBackgroundState();
}

class _OutputBackgroundState extends State<OutputBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  late OutputBackgroundStyle _oldStyle = widget.style;
  ui.Image? _shown;
  ui.Image? _previous;
  bool _isFading = false;

  @override
  void initState() {
    super.initState();
    _shown = widget.image?.clone();
    _fade = AnimationController(
      vsync: this,
      duration: OutputBackground.fadeDuration,
    )..addStatusListener(_finish);
  }

  @override
  void didUpdateWidget(OutputBackground old) {
    super.didUpdateWidget(old);
    if (identical(old.image, widget.image)) return;
    _forgetPrevious();
    final before = _shown;
    _shown = widget.image?.clone();
    if (!widget.fadesImage) return before?.dispose();
    _previous = before;
    _oldStyle = old.style;
    _isFading = true;
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    _previous?.dispose();
    _shown?.dispose();
    super.dispose();
  }

  void _finish(AnimationStatus status) {
    if (status.isCompleted) setState(_forgetPrevious);
  }

  void _forgetPrevious() {
    _fade.stop();
    _isFading = false;
    _previous?.dispose();
    _previous = null;
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        if (_isFading)
          switch (_previous) {
            final previous? => RawImage(image: previous, fit: BoxFit.cover),
            null => _color(_oldStyle),
          },
        switch (widget.image) {
          final image? => RawImage(
            key: const ValueKey('background-shown'),
            image: image,
            fit: BoxFit.cover,
            opacity: _isFading ? _fade : null,
          ),
          null when _isFading => FadeTransition(
            opacity: _fade,
            child: _color(widget.style),
          ),
          null => _color(widget.style),
        },
      ],
    ),
  );

  Widget _color(OutputBackgroundStyle style) => DecoratedBox(
    decoration: BoxDecoration(gradient: style.gradient),
    child: const SizedBox.expand(),
  );
}
