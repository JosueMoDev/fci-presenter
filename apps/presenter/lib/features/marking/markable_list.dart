import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/marking/mark_notifier.dart';
import 'package:presenter/features/marking/markable.dart';

class MarkableList extends ConsumerStatefulWidget {
  const new({
    required this.items,
    required this.builder,
    this.query = '',
    this.searchFocus,
    this.storageId,
    super.key,
  });

  final List<Markable> items;
  final Widget Function(ScrollController scroll, int firstRow) builder;
  final String query;
  final FocusNode? searchFocus;
  final Object? storageId;

  @override
  ConsumerState<MarkableList> createState() => _MarkableListState();
}

class _MarkableListState extends ConsumerState<MarkableList> {
  static const _maxJumps = 40;
  static const _nearRows = 20;
  static const _rowsBefore = 30;

  final _scroll = ScrollController();
  late final MarkNotifier _marks = ref.read(markProvider.notifier);
  late int _firstRow = _storedRow();
  bool _startsAtFirst = false;

  @override
  void initState() {
    super.initState();
    _show();
    final marked = ref.read(markProvider);
    if (marked != null) _reveal(marked, jumps: 0);
  }

  @override
  void didUpdateWidget(MarkableList old) {
    super.didUpdateWidget(old);
    _show();
    if (widget.query != old.query) {
      _startsAtFirst = widget.query.trim().isNotEmpty;
      _markLater(_startsAtFirst ? widget.items.firstOrNull?.id : null);
      return;
    }
    _keepMark(old.items);
  }

  @override
  void dispose() {
    _marks.hideGroup(this);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(markProvider, (_, marked) {
      if (marked != null) _reveal(marked, jumps: 0);
    });
    return widget.builder(_scroll, _firstRow);
  }

  void _show() =>
      _marks.showGroup(this, widget.items, searchFocus: widget.searchFocus);

  void _keepMark(List<Markable> before) {
    final items = widget.items;
    if (items.isEmpty) return;
    final marked = ref.read(markProvider);
    final isFirst = marked == null || marked == before.firstOrNull?.id;
    if (_startsAtFirst && isFirst) {
      if (marked != items.first.id) _markLater(items.first.id);
      return;
    }
    final index = before.indexWhere((item) => item.id == marked);
    if (index < 0 || items.any((item) => item.id == marked)) return;
    _markLater(items[min(index, items.length - 1)].id);
  }

  void _markLater(Object? id) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _marks.id = id;
      });

  void _reveal(Object id, {required int jumps}) {
    final index = widget.items.indexWhere((item) => item.id == id);
    if (index < 0 || jumps > _maxJumps) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isHere = mounted && ref.read(markProvider) == id;
      if (!isHere || !_scroll.hasClients || _marks.isBuilt(id)) return;
      _jumpTowards(index, isFirst: jumps == 0);
      _reveal(id, jumps: jumps + 1);
    });
  }

  void _jumpTowards(int index, {required bool isFirst}) {
    final built = [
      for (final (place, item) in widget.items.indexed)
        if (_marks.isBuilt(item.id)) place,
    ];
    final isNear = built.any((place) => (place - index).abs() <= _nearRows);
    if (isFirst && !isNear) {
      _startAt(max(0, index - _rowsBefore));
      return;
    }
    final position = _scroll.position;
    final isAfter = built.every((place) => place < index);
    final step = isAfter
        ? position.viewportDimension
        : -position.viewportDimension;
    _scroll.jumpTo(
      (position.pixels + step).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  void _startAt(int row) {
    setState(() => _firstRow = row);
    final storageId = widget.storageId;
    if (storageId != null) {
      PageStorage.maybeOf(context)
          ?.writeState(context, row, identifier: storageId);
    }
    _scroll.jumpTo(0);
  }

  int _storedRow() {
    final storageId = widget.storageId;
    if (storageId == null) return 0;
    final stored = PageStorage.maybeOf(context)
        ?.readState(context, identifier: storageId);
    return stored is int ? stored : 0;
  }
}
