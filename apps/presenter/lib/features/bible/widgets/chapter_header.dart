import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/overline.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class ChapterHeader extends ConsumerWidget {
  const new({required this.chapter, super.key});

  static const double _height = 56;
  static const double _progressHeight = 2;

  final BibleChapter chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selected, isLoading) = ref.watch(
      bibleProvider.select((state) => (state.selectedVerse, state.isLoading)),
    );
    return Column(
      children: [
        SizedBox(
          height: _progressHeight,
          child: isLoading ? const LinearProgressIndicator() : null,
        ),
        Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          alignment: Alignment.center,
          child: _action(ref, selected),
        ),
      ],
    );
  }

  Widget _action(WidgetRef ref, int? selected) {
    final reference = selected == null
        ? null
        : chapter.serviceReference(selected);
    if (reference == null) {
      return const Overline('Clic proyecta · clic derecho solo marca');
    }
    return OutlinedButton.icon(
      onPressed: () => ref.read(servicePlanProvider.notifier).add(reference),
      icon: const Icon(Icons.add, size: 18),
      label: Text('Agregar ${reference.title} al servicio'),
    );
  }
}
