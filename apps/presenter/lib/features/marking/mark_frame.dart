import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/marking/mark_notifier.dart';

class MarkFrame extends ConsumerStatefulWidget {
  const new({required this.id, required this.child, super.key});

  final Object id;
  final Widget child;

  @override
  ConsumerState<MarkFrame> createState() => _MarkFrameState();
}

class _MarkFrameState extends ConsumerState<MarkFrame> {
  static const double _width = 2;
  static const Key _markedKey = ValueKey('marked-item');

  final GlobalKey _childKey = GlobalKey();
  late final MarkNotifier _marks = ref.read(markProvider.notifier);
  bool _wasMarked = false;

  @override
  void initState() {
    super.initState();
    _marks.addBuilt(widget.id);
  }

  @override
  void didUpdateWidget(MarkFrame old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    _marks
      ..removeBuilt(old.id)
      ..addBuilt(widget.id);
  }

  @override
  void dispose() {
    _marks.removeBuilt(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMarked = ref.watch(
      markProvider.select((marked) => marked == widget.id),
    );
    if (isMarked && !_wasMarked) _revealAfterLayout();
    _wasMarked = isMarked;
    return DecoratedBox(
      key: isMarked ? _markedKey : null,
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
        border: isMarked
            ? Border.all(color: context.palette.text, width: _width)
            : null,
      ),
      child: KeyedSubtree(key: _childKey, child: widget.child),
    );
  }

  void _revealAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        for (final policy in [
          ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ]) {
          if (!mounted) return;
          await Scrollable.ensureVisible(context, alignmentPolicy: policy);
        }
      });
}
