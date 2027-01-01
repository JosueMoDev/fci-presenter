import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/features/service_plan/writing/styled_controller.dart';

typedef WrittenLine = ({StyledController controller, FocusNode focus});

class PointsWriting extends ChangeNotifier {
  new({required Sermon sermon, String? at})
    : _sermon = sermon,
      _outline = PointOutline.of(sermon.points) {
    _keepLines();
    final start = _outline.lines
        .where((line) => line.id == at)
        .followedBy(_outline.lines)
        .first;
    _goTo((id: start.id, offset: start.text.text.length));
  }

  final Map<String, WrittenLine> _lines = {};
  Sermon _sermon;
  PointOutline _outline;
  String _activeId = '';
  int? _browsed;

  List<OutlineLine> get lines => _outline.lines;

  Sermon get sermon => _sermon.copyWith(points: _outline.points);

  Set<TextFormat> get formats =>
      _lines[_activeId]?.controller.formats ?? const {};

  bool get canBeSubpoint => _outline.indexOf(_activeId) > 0;

  bool get isSubpoint =>
      canBeSubpoint && lines[_outline.indexOf(_activeId)].isSubpoint;

  int get shownPoint => _outline.points.isEmpty
      ? 0
      : (_browsed ?? _outline.pointAt(_activeId) ?? 0).clamp(
          0,
          _outline.points.length - 1,
        );

  WrittenLine lineOf(OutlineLine line) =>
      _lines.putIfAbsent(line.id, () => _newLine(line));

  int numberOf(int index) => _outline.numberOf(index);

  void browse(int step) {
    _browsed = shownPoint + step;
    notifyListeners();
  }

  void project(PointsMode mode) {
    _sermon = _sermon.copyWith(pointsMode: mode);
    notifyListeners();
  }

  void toggle(TextFormat format) {
    _lines[_activeId]?.controller.toggle(format);
    focusActive();
  }

  void toggleSubpoint() => level(isSubpoint: !isSubpoint);

  void level({required bool isSubpoint}) {
    _outline = _outline.withLevel(_activeId, isSubpoint: isSubpoint);
    focusActive();
    notifyListeners();
  }

  void move(int step) {
    _outline = _outline.moved(_activeId, step);
    focusActive();
    notifyListeners();
  }

  void breakLine() {
    final controller = _lines[_activeId]?.controller;
    if (controller == null || !controller.selection.isValid) return;
    final TextSelection(:start, :end) = controller.selection;
    final styled = controller.styled;
    _outline = _outline.withText(
      _activeId,
      styled.part(0, start).joinedWith(styled.part(end)),
    );
    _use(_outline.split(_activeId, start));
  }

  void paste(String id, TextSelection replaced, String written) =>
      _use(_outline.pasted(id, replaced.start, replaced.end, written));

  void joinWithPrevious() => _use(_outline.joinedWithPrevious(_activeId));

  void joinWithNext() {
    final next = _outline.indexOf(_activeId) + 1;
    if (next < lines.length) _use(_outline.joinedWithPrevious(lines[next].id));
  }

  bool goToLine(int step, {required bool atStart}) {
    final index = _outline.indexOf(_activeId) + step;
    if (index < 0 || index >= lines.length) return false;
    final line = lines[index];
    _goTo((id: line.id, offset: atStart ? 0 : line.text.text.length));
    return true;
  }

  void focusActive() => _lines[_activeId]?.focus.requestFocus();

  void _use((PointOutline, OutlinePlace) change) {
    _outline = change.$1;
    _keepLines();
    _goTo(change.$2);
  }

  void _goTo(OutlinePlace place) {
    _activeId = place.id;
    _browsed = null;
    _lines[place.id]?.controller.selection = TextSelection.collapsed(
      offset: place.offset,
    );
    focusActive();
    notifyListeners();
  }

  void _keepLines() {
    final ids = {for (final line in lines) line.id};
    final removed = [
      for (final id in _lines.keys)
        if (!ids.contains(id)) id,
    ].map(_lines.remove).nonNulls.toList();
    for (final line in lines) {
      final controller = lineOf(line).controller;
      if (controller.styled != line.text) controller.show(line.text);
    }
    if (removed.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      removed.forEach(_disposeLine);
    });
  }

  WrittenLine _newLine(OutlineLine line) {
    final controller = StyledController(line.text);
    final focus = FocusNode();
    controller.addListener(() => _follow(line.id));
    focus.addListener(() {
      if (focus.hasFocus && _activeId != line.id) _follow(line.id);
    });
    return (controller: controller, focus: focus);
  }

  void _follow(String id) {
    final written = _lines[id];
    if (written == null || !written.focus.hasFocus) return;
    _activeId = id;
    _browsed = null;
    _outline = _outline.withText(id, written.controller.styled);
    notifyListeners();
  }

  void _disposeLine(WrittenLine line) {
    line.controller.dispose();
    line.focus.dispose();
  }

  @override
  void dispose() {
    _lines.values.forEach(_disposeLine);
    super.dispose();
  }
}
