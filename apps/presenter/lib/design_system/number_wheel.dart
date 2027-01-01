import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/keyboard_state.dart';
import 'package:presenter/design_system/spacing.dart';

class NumberWheel extends StatefulWidget {
  const new({
    required this.value,
    required this.count,
    required this.unit,
    required this.label,
    required this.onChanged,
    this.autofocus = false,
    super.key,
  });

  static const double rowHeight = 44;
  static const int visibleRows = 5;
  static const double height = rowHeight * visibleRows;

  final int value;
  final int count;
  final String unit;
  final String label;
  final ValueChanged<int> onChanged;
  final bool autofocus;

  @override
  State<NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<NumberWheel> {
  static const double _scrollStep = 20;
  static const double _throwSeconds = 0.12;
  static const double _numberWidth = 56;
  static const double _unitWidth = 44;
  static const double _centerSize = 30;
  static const double _sideSize = 22;
  static const _turn = Duration(milliseconds: 180);
  static const _typingPause = Duration(milliseconds: 1500);

  late double _position = widget.value.toDouble();
  bool _isDragging = false;
  bool _isFocused = false;
  double _scrolled = 0;
  Duration? _typedAt;

  @override
  void didUpdateWidget(NumberWheel old) {
    super.didUpdateWidget(old);
    if (widget.value != _valueAt(_position)) {
      _position = widget.value.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      container: true,
      label: widget.label,
      value: '${widget.value}',
      increasedValue: '${(widget.value + 1) % widget.count}',
      decreasedValue: '${(widget.value - 1) % widget.count}',
      onIncrease: () => _turnBy(1),
      onDecrease: () => _turnBy(-1),
      child: ExcludeSemantics(
        child: Focus(
          autofocus: widget.autofocus,
          onFocusChange: (isFocused) => setState(() {
            _isFocused = isFocused;
            _typedAt = null;
          }),
          onKeyEvent: _onKeyEvent,
          child: Builder(
            builder: (context) => Listener(
              onPointerSignal: _onPointerSignal,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  Focus.of(context).requestFocus();
                  _turnBy(_rowsFromCenter(details.localPosition.dy));
                },
                onVerticalDragStart: (_) {
                  Focus.of(context).requestFocus();
                  _isDragging = true;
                },
                onVerticalDragUpdate: (details) => _moveTo(
                  _position - details.delta.dy / NumberWheel.rowHeight,
                ),
                onVerticalDragEnd: (details) => _settle(
                  -details.velocity.pixelsPerSecond.dy /
                      NumberWheel.rowHeight *
                      _throwSeconds,
                ),
                onVerticalDragCancel: () => _settle(0),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Spacing.controlRadius),
                    border: Border.all(
                      width: 2,
                      color: _isFocused ? palette.focus : Colors.transparent,
                    ),
                  ),
                  child: SizedBox(
                    height: NumberWheel.height,
                    child: ClipRect(
                      child: TweenAnimationBuilder(
                        tween: Tween<double>(end: _position),
                        duration: _isDragging ? Duration.zero : _turn,
                        curve: Curves.easeOut,
                        builder: (context, position, _) =>
                            _numbers(context, position),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numbers(BuildContext context, double position) {
    const reach = NumberWheel.visibleRows ~/ 2 + 1;
    final center = position.round();
    return Stack(
      children: [
        for (var row = center - reach; row <= center + reach; row++)
          Positioned(
            left: 0,
            right: 0,
            top: NumberWheel.rowHeight * (row - position + reach - 1),
            height: NumberWheel.rowHeight,
            child: _number(context, row, (row - position).abs()),
          ),
      ],
    );
  }

  Widget _number(BuildContext context, int row, double distance) {
    final palette = context.palette;
    final closeness = max(0, 1 - distance).toDouble();
    final fade = distance <= 1 ? 1.0 : max(0.35, 1 - (distance - 1) * 0.5);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        SizedBox(
          width: _numberWidth,
          child: Text(
            '${row % widget.count}',
            textAlign: TextAlign.right,
            maxLines: 1,
            style: TextStyle(
              fontSize: _sideSize + (_centerSize - _sideSize) * closeness,
              height: 1.2,
              color: Color.lerp(
                palette.mutedText,
                palette.text,
                closeness,
              )?.withValues(alpha: fade),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        SizedBox(
          width: _unitWidth,
          child: Text(
            distance < 0.5 ? widget.unit : '',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  int _rowsFromCenter(double y) =>
      (y / NumberWheel.rowHeight).floor().clamp(
        0,
        NumberWheel.visibleRows - 1,
      ) -
      NumberWheel.visibleRows ~/ 2;

  int _valueAt(double position) => position.round() % widget.count;

  void _turnBy(int rows) => _moveTo((_position.round() + rows).toDouble());

  void _settle(double thrown) {
    _isDragging = false;
    _moveTo((_position + thrown).roundToDouble());
  }

  void _moveTo(double position) {
    final before = _valueAt(_position);
    setState(() => _position = position);
    final value = _valueAt(position);
    if (value != before) widget.onChanged(value);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      _scrolled += event.scrollDelta.dy;
      final rows = (_scrolled / _scrollStep).truncate();
      if (rows == 0) return;
      _scrolled = 0;
      _turnBy(rows.clamp(-NumberWheel.visibleRows, NumberWheel.visibleRows));
    });
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !KeyboardState.hasNoModifier) {
      return KeyEventResult.ignored;
    }
    final digit = int.tryParse(event.character ?? '');
    if (digit != null) {
      _type(digit, event.timeStamp);
      return KeyEventResult.handled;
    }
    _typedAt = null;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _turnBy(1);
      case LogicalKeyboardKey.arrowUp:
        _turnBy(-1);
      case LogicalKeyboardKey.arrowRight:
        node.focusInDirection(TraversalDirection.right);
      case LogicalKeyboardKey.arrowLeft:
        node.focusInDirection(TraversalDirection.left);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _type(int digit, Duration now) {
    final typedAt = _typedAt;
    final isSecond = typedAt != null && now - typedAt < _typingPause;
    final both = widget.value * 10 + digit;
    final joins = isSecond && widget.value < 10 && both < widget.count;
    _typedAt = joins ? null : now;
    _moveTo((joins ? both : digit).toDouble());
  }
}
