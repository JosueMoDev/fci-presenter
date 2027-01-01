import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/text_shade.dart';
import 'package:presenter/output/visitors_sizes.dart';

class OutputVisitors extends StatefulWidget {
  const new({
    required this.fragment,
    this.theme = const ProjectionTheme(),
    this.textSize = OutputTextSize.normal,
    this.isShaded = false,
    this.isAnimated = true,
    super.key,
  });

  static const fadeDuration = Duration(milliseconds: 700);
  static const maxDelay = Duration(seconds: 1);

  final Fragment fragment;
  final ProjectionTheme theme;
  final OutputTextSize textSize;
  final bool isShaded;
  final bool isAnimated;

  @override
  State<OutputVisitors> createState() => _OutputVisitorsState();
}

class _OutputVisitorsState extends State<OutputVisitors>
    with SingleTickerProviderStateMixin {
  static const _step = Duration(milliseconds: 250);
  static const double _lineWidthFactor = 0.25;
  static const double _lineHeightFactor = 0.005;

  late final AnimationController _arrival;
  VisitorsSizes? _sizes;

  List<String> get _names => widget.fragment.names;

  Duration get _delay {
    final needed = _step * _names.length;
    return needed < OutputVisitors.maxDelay ? needed : OutputVisitors.maxDelay;
  }

  @override
  void initState() {
    super.initState();
    _arrival = AnimationController(
      vsync: this,
      duration: _delay + OutputVisitors.fadeDuration,
    );
    if (widget.isAnimated) {
      _arrival.forward();
    } else {
      _arrival.value = 1;
    }
  }

  @override
  void didUpdateWidget(OutputVisitors old) {
    super.didUpdateWidget(old);
    final isSame =
        old.fragment == widget.fragment &&
        old.theme == widget.theme &&
        old.textSize == widget.textSize;
    if (!isSame) _sizes = null;
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: LayoutBuilder(
      builder: (_, constraints) => _buildFor(_sizesFor(constraints.biggest)),
    ),
  );

  VisitorsSizes _sizesFor(Size screen) {
    final known = _sizes;
    if (known != null && known.screen == screen) return known;
    return _sizes = VisitorsSizes.largestThatFit(
      message: widget.fragment.text,
      names: _names,
      screen: screen,
      theme: widget.theme,
      textSize: widget.textSize,
    );
  }

  Widget _buildFor(VisitorsSizes sizes) {
    return Padding(
      padding: sizes.margin,
      child: Center(
        child: TextShade(
          isShown: widget.isShaded,
          screenHeight: sizes.screen.height,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(widget.fragment.text, sizes.message),
              SizedBox(
                height: sizes.separation,
                child: Center(child: _rule(sizes)),
              ),
              for (final (index, name) in _names.indexed)
                Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 0 : sizes.rowGap),
                  child: FadeTransition(
                    key: ValueKey('visitor-name-$index'),
                    opacity: _arrivalOf(index),
                    child: _line(name, sizes.name),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Animation<double> _arrivalOf(int index) {
    final total = _delay + OutputVisitors.fadeDuration;
    final start = _delay * (index / _names.length);
    return _arrival.drive(
      CurveTween(
        curve: Interval(
          start.inMicroseconds / total.inMicroseconds,
          (start + OutputVisitors.fadeDuration).inMicroseconds /
              total.inMicroseconds,
          curve: Curves.easeOut,
        ),
      ),
    );
  }

  Widget _rule(VisitorsSizes sizes) {
    final height = sizes.screen.height * _lineHeightFactor;
    return Container(
      width: sizes.screen.height * _lineWidthFactor,
      height: height,
      decoration: BoxDecoration(
        color: OutputStyle.warmLine,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  Widget _line(String text, double fontSize) => RichText(
    text: TextSpan(text: text, style: OutputStyle.text(fontSize, widget.theme)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  );
}
