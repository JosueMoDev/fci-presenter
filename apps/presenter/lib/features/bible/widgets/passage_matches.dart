import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/reveal_range.dart';
import 'package:presenter/design_system/skipped_by_tab.dart';
import 'package:presenter/design_system/spacing.dart';

class PassageMatches extends StatefulWidget {
  const new({
    required this.matches,
    required this.marked,
    required this.onOpen,
    super.key,
  });

  final List<VerseMatch> matches;
  final int? marked;
  final ValueChanged<int> onOpen;

  @override
  State<PassageMatches> createState() => _PassageMatchesState();
}

class _PassageMatchesState extends State<PassageMatches> {
  static const double _rowHeight = 100;
  static const double _markWidth = 2;

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _revealMarked();
  }

  @override
  void didUpdateWidget(PassageMatches old) {
    super.didUpdateWidget(old);
    final isNewSearch = old.matches != widget.matches;
    if (isNewSearch && _scroll.hasClients) _scroll.jumpTo(0);
    if (isNewSearch || old.marked != widget.marked) _revealMarked();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _revealMarked() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final marked = widget.marked;
    if (!mounted || marked == null) return;
    revealRange(_scroll, marked * _rowHeight, (marked + 1) * _rowHeight);
  });

  @override
  Widget build(BuildContext context) => ListView.builder(
    controller: _scroll,
    padding: const EdgeInsets.only(bottom: Spacing.large),
    itemExtent: _rowHeight,
    itemCount: widget.matches.length,
    itemBuilder: (context, index) {
      final isMarked = index == widget.marked;
      return DecoratedBox(
        key: isMarked ? const ValueKey('marked-match') : null,
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Spacing.controlRadius),
          border: isMarked
              ? Border.all(color: context.palette.text, width: _markWidth)
              : null,
        ),
        child: _tile(context, index, isMarked: isMarked),
      );
    },
  );

  Widget _tile(BuildContext context, int index, {required bool isMarked}) {
    final match = widget.matches[index];
    return MergeSemantics(
      child: Semantics(
        selected: isMarked,
        liveRegion: isMarked,
        child: SkippedByTab(
          builder: (focusNode) => InkWell(
            key: ValueKey('passage-match-${match.citation}'),
            focusNode: focusNode,
            borderRadius: BorderRadius.circular(Spacing.controlRadius),
            onTap: () => widget.onOpen(index),
            child: Padding(
              padding: const EdgeInsets.all(Spacing.small),
              child: _text(context, match),
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context, VerseMatch match) {
    final texts = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          match.citation,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: texts.labelLarge?.copyWith(color: context.palette.accent),
        ),
        Flexible(
          child: Text(
            match.verse.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: texts.bodyMedium,
          ),
        ),
      ],
    );
  }
}
