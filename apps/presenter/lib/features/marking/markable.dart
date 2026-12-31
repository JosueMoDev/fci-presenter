import 'package:flutter/widgets.dart';

@immutable
class Markable {
  const new({
    required this.id,
    this.onOpen,
    this.onProject,
    this.onProjectTo,
    this.onAdd,
    this.onRemove,
    this.onMove,
  });

  final Object id;
  final VoidCallback? onOpen;
  final VoidCallback? onProject;
  final VoidCallback? onProjectTo;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final ValueChanged<int>? onMove;
}
