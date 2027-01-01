import 'package:flutter/widgets.dart';

class KeptFocus extends StatefulWidget {
  const new({required this.isEnabled, required this.builder, super.key});

  final bool isEnabled;
  final Widget Function(FocusNode focusNode) builder;

  @override
  State<KeptFocus> createState() => _KeptFocusState();
}

class _KeptFocusState extends State<KeptFocus> {
  final _focusNode = FocusNode();
  bool _isWaiting = false;

  @override
  void didUpdateWidget(KeptFocus old) {
    super.didUpdateWidget(old);
    if (old.isEnabled && !widget.isEnabled) {
      _isWaiting = _focusNode.hasPrimaryFocus;
    } else if (_isWaiting && widget.isEnabled) {
      _isWaiting = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _recover());
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_focusNode);

  void _recover() {
    if (!mounted) return;
    final isFree = FocusManager.instance.primaryFocus is FocusScopeNode;
    final isInFront = ModalRoute.of(context)?.isCurrent ?? true;
    if (isFree && isInFront) _focusNode.requestFocus();
  }
}
