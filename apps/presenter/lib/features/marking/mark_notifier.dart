import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/marking/markable.dart';

final NotifierProvider<MarkNotifier, Object?> markProvider = NotifierProvider(
  MarkNotifier.new,
);

typedef _MarkableGroup = ({List<Markable> items, FocusNode? searchFocus});

class MarkNotifier extends Notifier<Object?> {
  final _groups = <Object, _MarkableGroup>{};
  final _builtIds = <Object>{};

  @override
  Object? build() => null;

  _MarkableGroup? get _active =>
      _groups.values.where((group) => group.items.isNotEmpty).lastOrNull;

  bool get hasItems => _active != null;

  bool get isSearching => _active?.searchFocus?.hasFocus ?? false;

  Markable? get marked =>
      _active?.items.where((item) => item.id == state).firstOrNull;

  void showGroup(
    Object owner,
    List<Markable> items, {
    FocusNode? searchFocus,
  }) => _groups[owner] = (items: items, searchFocus: searchFocus);

  void hideGroup(Object owner) => _groups.remove(owner);

  bool isBuilt(Object id) => _builtIds.contains(id);

  void addBuilt(Object id) => _builtIds.add(id);

  void removeBuilt(Object id) => _builtIds.remove(id);

  Object? get id => state;

  set id(Object? id) => state = id;

  void clear() => state = null;

  void move(int step) {
    final items = _active?.items;
    if (items == null) return;
    final current = items.indexWhere((item) => item.id == state);
    final next = switch (current) {
      -1 when step > 0 => 0,
      -1 => items.length - 1,
      _ => (current + step).clamp(0, items.length - 1),
    };
    state = items[next].id;
  }
}
