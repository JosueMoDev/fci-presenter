import 'dart:async';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/output/picture_cache.dart';

class ReadyPicture extends StatefulWidget {
  const new({
    required this.state,
    required this.pictures,
    required this.builder,
    super.key,
  });

  final ProjectionState state;
  final PictureCache? pictures;
  final Widget Function(ProjectionState state, ui.Image? picture) builder;

  @override
  State<ReadyPicture> createState() => _ReadyPictureState();
}

class _ReadyPictureState extends State<ReadyPicture> {
  ProjectionState _shown = const ProjectionState();
  ui.Image? _picture;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(ReadyPicture old) {
    super.didUpdateWidget(old);
    final isSame = old.state == widget.state && old.pictures == widget.pictures;
    if (!isSame) _follow();
  }

  @override
  void dispose() {
    _picture?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_shown.copyWith(mode: widget.state.mode), _picture);

  void _follow() {
    final wanted = widget.state.liveFragment?.picture;
    final pictures = widget.pictures;
    if (wanted == null || pictures == null) return _show(null);
    final ready = pictures.take(wanted);
    if (ready != null) _show(ready);
    unawaited(_load(pictures, wanted, isShown: ready != null));
  }

  Future<void> _load(
    PictureCache pictures,
    Picture wanted, {
    required bool isShown,
  }) async {
    final state = widget.state;
    bool isWanted() =>
        mounted && widget.pictures == pictures && widget.state == state;
    if (!isShown) {
      final picture = await pictures.load(wanted, isWanted: isWanted);
      if (!isWanted()) return picture?.dispose();
      if (picture != null) setState(() => _show(picture));
    }
    for (final neighbor in _neighborsOf(state)) {
      if (!isWanted()) return;
      await pictures.prepare(neighbor, isWanted: isWanted);
    }
  }

  Iterable<Picture> _neighborsOf(ProjectionState state) {
    final fragments = state.liveContent?.fragments ?? const <Fragment>[];
    final live = fragments.indexWhere((it) => it == state.liveFragment);
    return [
      fragments.elementAtOrNull(live + 1)?.picture,
      if (live > 0) fragments[live - 1].picture,
    ].nonNulls;
  }

  void _show(ui.Image? picture) {
    _picture?.dispose();
    _picture = picture;
    _shown = widget.state;
  }
}
