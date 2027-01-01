import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/writing/cited_passages.dart';

class CitationNotices extends ConsumerWidget {
  const new({
    required this.points,
    required this.accepted,
    required this.onAccept,
    super.key,
  });

  static const _maxNotices = 2;

  final List<SermonPoint> points;
  final Set<WrittenCitation> accepted;
  final ValueChanged<WrittenCitation> onAccept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(servicePlanProvider.select((state) => state.plan));
    final books = ref.watch(citableBibleProvider).value?.books ?? const [];
    final offered = [
      for (final citation in citationsInPoints(points, books))
        if (!isAlreadyIn(plan, citation) &&
            ref.watch(citedPassageProvider(citation)).value != null)
          citation,
    ];
    final shown = [
      ...offered.where((citation) => !accepted.contains(citation)),
      ...offered.where(accepted.contains),
    ].take(_maxNotices);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.small,
      children: [for (final citation in shown) _notice(context, citation)],
    );
  }

  Widget _notice(BuildContext context, WrittenCitation citation) {
    final isAccepted = accepted.contains(citation);
    return Container(
      constraints: const BoxConstraints(minHeight: Spacing.tallControlHeight),
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: context.palette.accentSurface,
        borderRadius: BorderRadius.circular(Spacing.controlRadius),
      ),
      child: Row(
        spacing: 10,
        children: [
          LineIcon(
            isAccepted ? LineIcons.check : LineIcons.book,
            size: 18,
            color: context.palette.accent,
          ),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: labelOf(citation),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(
                      text: isAccepted
                          ? ' se agregará al guardar'
                          : ' está en tus puntos',
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!isAccepted)
            TextButton(
              onPressed: () => onAccept(citation),
              child: const Text('Agregar a versículos'),
            ),
        ],
      ),
    );
  }
}

Set<WrittenCitation> citationsInPoints(
  List<SermonPoint> points,
  List<BibleBook> books,
) => {
  for (final point in points)
    for (final text in [point.styled, ...point.subpoints])
      ...citationsIn(text.text, books),
};
