import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';

class FileDropArea extends StatefulWidget {
  const new({
    required this.isEnabled,
    required this.onDrop,
    required this.builder,
    super.key,
  });

  final bool isEnabled;
  final ValueChanged<List<XFile>> onDrop;
  final Widget Function({required bool isOver}) builder;

  @override
  State<FileDropArea> createState() => _FileDropAreaState();
}

class _FileDropAreaState extends State<FileDropArea> {
  bool _isOver = false;

  @override
  void initState() {
    super.initState();
    DesktopDrop.instance
      ..init()
      ..addRawDropEventListener(_receive);
  }

  @override
  void dispose() {
    DesktopDrop.instance.removeRawDropEventListener(_receive);
    super.dispose();
  }

  void _receive(DropEvent event) {
    final canDrop =
        widget.isEnabled && (ModalRoute.of(context)?.isCurrent ?? true);
    final isOver =
        canDrop && (event is DropEnterEvent || event is DropUpdateEvent);
    if (isOver != _isOver) setState(() => _isOver = isOver);
    if (canDrop && event is DropDoneEvent) widget.onDrop(event.files);
  }

  @override
  Widget build(BuildContext context) => widget.builder(isOver: _isOver);
}
