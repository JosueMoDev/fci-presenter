import 'package:flutter/widgets.dart';

class SkippedByTab extends StatefulWidget {
  const new({required this.builder, super.key});

  final Widget Function(FocusNode focusNode) builder;

  @override
  State<SkippedByTab> createState() => _SkippedByTabState();
}

class _SkippedByTabState extends State<SkippedByTab> {
  final _focusNode = FocusNode(skipTraversal: true, canRequestFocus: false);

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_focusNode);
}
