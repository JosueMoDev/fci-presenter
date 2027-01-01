import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:high_sierra_spike/bridge.dart';
import 'package:high_sierra_spike/frame_meter.dart';
import 'package:material_ui/material_ui.dart';

const _backgrounds = ['assets/background_1.png', 'assets/background_2.png'];
const _measureDuration = Duration(seconds: 10);
const _fade = Duration(milliseconds: 250);

class OutputScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<OutputScreen> createState() => _OutputScreenState();
}

class _OutputScreenState extends State<OutputScreen>
    with TickerProviderStateMixin {
  String _text = '';
  int _background = 0;
  bool _isMeasuring = false;

  @override
  void initState() {
    super.initState();
    listenMessages(_receive);
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  Future<void> _announce() async {
    for (final asset in _backgrounds) {
      if (!mounted) return;
      await precacheImage(AssetImage(asset), context);
    }
    if (!mounted) return;
    final size = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    sendMessage({
      'type': 'ready',
      'width': size.width * ratio,
      'height': size.height * ratio,
    });
  }

  void _receive(Message message) {
    switch (message) {
      case {'type': 'line', 'text': final String text, 'sentAt': final num at}:
        unawaited(_show(text, at));
      case {'type': 'background'}:
        _nextBackground();
      case {'type': 'measure'}:
        unawaited(_measure());
    }
  }

  void _nextBackground() =>
      setState(() => _background = (_background + 1) % _backgrounds.length);

  Future<void> _show(String text, num sentAt) async {
    setState(() => _text = text);
    await SchedulerBinding.instance.endOfFrame;
    final shown = Completer<void>();
    SchedulerBinding.instance.scheduleFrameCallback((_) => shown.complete());
    await shown.future;
    final latency = DateTime.now().millisecondsSinceEpoch - sentAt;
    sendMessage({'type': 'shown', 'latency': latency});
  }

  Future<void> _measure() async {
    if (_isMeasuring) return;
    _isMeasuring = true;
    var step = 0;
    final changes = Timer.periodic(const Duration(milliseconds: 500), (_) {
      step++;
      setState(() => _text = 'Prueba de fluidez\ncambio número $step');
      if (step.isEven) _nextBackground();
    });
    final result = await measureFrames(this, _measureDuration);
    changes.cancel();
    _isMeasuring = false;
    sendMessage(result);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: _fade,
          child: Image.asset(
            _backgrounds[_background],
            key: ValueKey(_background),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66000000), Color(0xB3000000)],
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: _fade,
          child: _OutputText(_text, key: ValueKey(_text)),
        ),
      ],
    ),
  );
}

class _OutputText extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: EdgeInsets.all(height * 0.08),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: height * 0.11,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
