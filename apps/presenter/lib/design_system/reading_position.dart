import 'package:flutter/widgets.dart';

class ReadingPosition extends StatelessWidget {
  const new(this.position, {required this.child, super.key});

  final double position;
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalOrder(
    order: NumericFocusOrder(position),
    child: FocusTraversalGroup(child: child),
  );
}
