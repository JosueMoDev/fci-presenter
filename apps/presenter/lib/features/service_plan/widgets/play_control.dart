import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/play_item.dart';

typedef PlayAction = ({String label, LineIcons icon, VoidCallback onPressed});

class PlayControl extends ConsumerStatefulWidget {
  const new({
    required this.content,
    required this.label,
    required this.builder,
    this.fragment,
    this.stopsWhenLive = false,
    super.key,
  });

  final ProjectableContent content;
  final Fragment? fragment;
  final bool stopsWhenLive;
  final String label;
  final Widget Function(BuildContext context, PlayAction action) builder;

  @override
  ConsumerState<PlayControl> createState() => _PlayControlState();
}

class _PlayControlState extends ConsumerState<PlayControl> {
  static const _doubleClick = Duration(milliseconds: 500);

  Timer? _justStarted;
  bool _isStoppable = false;

  @override
  void dispose() {
    _justStarted?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final outputs = ref.watch(outputsProvider);
    final isStoppable = ref.watch(
      projectionProvider.select(
        (projection) => canStop(
          projection,
          outputs,
          widget.content,
          fragment: widget.fragment,
          stopsWhenLive: widget.stopsWhenLive,
        ),
      ),
    );
    if (isStoppable && !_isStoppable) {
      _justStarted?.cancel();
      _justStarted = Timer(_doubleClick, () {});
    }
    _isStoppable = isStoppable;
    return widget.builder(context, (
      label: isStoppable ? 'Detener' : widget.label,
      icon: isStoppable ? LineIcons.eraser : LineIcons.play,
      onPressed: _press,
    ));
  }

  void _press() {
    if (_isStoppable && (_justStarted?.isActive ?? false)) return;
    unawaited(
      playOrStop(
        context,
        widget.content,
        fragment: widget.fragment,
        stopsWhenLive: widget.stopsWhenLive,
      ),
    );
  }
}
