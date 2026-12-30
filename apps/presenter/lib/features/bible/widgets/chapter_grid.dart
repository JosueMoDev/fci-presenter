import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class ChapterGrid extends StatelessWidget {
  const new({
    required this.book,
    required this.shownNumber,
    required this.onOpen,
    super.key,
  });

  final BibleBook book;
  final int? shownNumber;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) => GridView.extent(
    key: ValueKey('chapters-${book.id}'),
    maxCrossAxisExtent: 84,
    mainAxisSpacing: Spacing.small,
    crossAxisSpacing: Spacing.small,
    childAspectRatio: 1.3,
    padding: const EdgeInsets.only(bottom: Spacing.large),
    children: [
      for (var number = 1; number <= book.chapterCount; number++)
        _button(context, number),
    ],
  );

  Widget _button(BuildContext context, int number) {
    final isShown = number == shownNumber;
    return Material(
      color: isShown ? context.palette.accent : context.palette.raised,
      borderRadius: BorderRadius.circular(Spacing.controlRadius),
      child: InkWell(
        key: ValueKey('chapter-$number'),
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        onTap: () => onOpen(number),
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
