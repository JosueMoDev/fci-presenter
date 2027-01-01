import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/reveal_range.dart';
import 'package:presenter/design_system/spacing.dart';

class ChapterGrid extends StatefulWidget {
  new({
    required this.book,
    required this.shownNumber,
    required this.markedNumber,
    required this.onOpen,
  }) : super(key: ValueKey('chapters-${book.id}'));

  static const columns = 6;

  final BibleBook book;
  final int? shownNumber;
  final int? markedNumber;
  final ValueChanged<int> onOpen;

  @override
  State<ChapterGrid> createState() => _ChapterGridState();
}

class _ChapterGridState extends State<ChapterGrid> {
  static const double _frame = 2;
  static const double _gap = 3;

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _revealMarked();
  }

  @override
  void didUpdateWidget(ChapterGrid old) {
    super.didUpdateWidget(old);
    if (old.markedNumber != widget.markedNumber) _revealMarked();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _revealMarked() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final marked = widget.markedNumber;
    if (!mounted || marked == null || !_scroll.hasClients) return;
    final position = _scroll.position;
    final rows = (widget.book.chapterCount / ChapterGrid.columns).ceil();
    final height =
        position.viewportDimension +
        position.maxScrollExtent -
        Spacing.large +
        Spacing.small;
    if (position.maxScrollExtent == 0) return;
    final rowHeight = height / rows;
    final top = (marked - 1) ~/ ChapterGrid.columns * rowHeight;
    revealRange(_scroll, top, top + rowHeight + Spacing.medium);
  });

  @override
  Widget build(BuildContext context) => GridView.count(
    controller: _scroll,
    crossAxisCount: ChapterGrid.columns,
    mainAxisSpacing: Spacing.small,
    crossAxisSpacing: Spacing.small,
    childAspectRatio: 1.3,
    padding: const EdgeInsets.only(bottom: Spacing.large),
    children: [
      for (var number = 1; number <= widget.book.chapterCount; number++)
        if (number == widget.markedNumber)
          _marked(context, number)
        else
          _button(context, number, Spacing.controlRadius),
    ],
  );

  Widget _marked(BuildContext context, int number) => Container(
    key: const ValueKey('marked-chapter'),
    padding: const EdgeInsets.all(_gap),
    decoration: BoxDecoration(
      border: Border.all(color: context.palette.accent, width: _frame),
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
    ),
    child: _button(context, number, Spacing.controlRadius - _frame - _gap),
  );

  Widget _button(BuildContext context, int number, double radius) {
    final isShown = number == widget.shownNumber;
    return Material(
      color: isShown ? context.palette.accent : context.palette.raised,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        key: ValueKey('chapter-$number'),
        borderRadius: BorderRadius.circular(radius),
        onTap: () => widget.onOpen(number),
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isShown ? context.palette.onAccent : context.palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
