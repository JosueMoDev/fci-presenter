import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/dashed_box.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/files/file_failure_text.dart';
import 'package:presenter/features/files/file_import_notifier.dart';
import 'package:presenter/features/files/picture_providers.dart';
import 'package:presenter/features/files/widgets/file_card.dart';
import 'package:presenter/features/files/widgets/file_drop_area.dart';
import 'package:presenter/features/marking/mark_frame.dart';
import 'package:presenter/features/marking/markable_list.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/markable_items.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

class FilesStep extends ConsumerWidget {
  const new({required this.addFocus, super.key});

  static const double _minCardWidth = 240;

  final FocusNode addFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(fileImportProvider);
    return FileDropArea(
      isEnabled: !files.isBusy,
      onDrop: (dropped) =>
          unawaited(ref.read(fileImportProvider.notifier).add(dropped)),
      builder: ({required isOver}) => MarkableList(
        items: markableItems(context, ref, ServiceSection.files),
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.medium,
          children: [
            _dropBox(context, ref, isOver: isOver, isBusy: files.isBusy),
            if (files.isBusy) const LinearProgressIndicator(),
            if (files.converting.firstOrNull case final video?)
              _converting(ref, video),
            if (files.rejected.isNotEmpty) _rejected(ref, files.rejected),
            _cards(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _dropBox(
    BuildContext context,
    WidgetRef ref, {
    required bool isOver,
    required bool isBusy,
  }) => DashedBox(
    color: isOver ? context.palette.accent : context.palette.fieldBorder,
    radius: Spacing.panelRadius,
    child: ColoredBox(
      color: isOver ? context.palette.accentSurface : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.large),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Spacing.medium,
          runSpacing: Spacing.medium,
          children: [
            Text(
              isOver
                  ? 'Suelta aquí los archivos'
                  : 'Arrastra aquí un PDF, fotos o videos',
            ),
            FilledButton.icon(
              key: const ValueKey('add-files'),
              focusNode: addFocus,
              onPressed: isBusy ? null : () => unawaited(_pick(ref)),
              icon: const LineIcon(LineIcons.add, size: 18),
              label: const Text('Agregar archivo'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _converting(WidgetRef ref, UnplayableVideo video) => Row(
    spacing: Spacing.medium,
    children: [
      const SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text('Convirtiendo ${video.name}…'),
        ),
      ),
      OutlinedButton(
        onPressed: () =>
            unawaited(ref.read(fileImportProvider.notifier).cancelConversion()),
        child: const Text('Cancelar'),
      ),
    ],
  );

  Widget _rejected(WidgetRef ref, List<RejectedFile> rejected) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(
            [
              'No se pudo agregar:',
              ...rejected.map(rejectedFileText),
            ].join('\n'),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Cerrar aviso',
        icon: const LineIcon(LineIcons.close, size: 18),
        onPressed: ref.read(fileImportProvider.notifier).dismiss,
      ),
    ],
  );

  Widget _cards(BuildContext context, WidgetRef ref) {
    final items = ref
        .watch(servicePlanProvider)
        .plan
        .itemsIn(ServiceSection.files);
    if (items.isEmpty) {
      return Text(
        'Todavía no hay archivos en este servicio.',
        style: TextStyle(color: context.palette.mutedText),
      );
    }
    return LayoutBuilder(
      builder: (_, constraints) {
        final columns =
            ((constraints.maxWidth + Spacing.medium) /
                    (_minCardWidth + Spacing.medium))
                .floor()
                .clamp(1, items.length < 2 ? 2 : 4);
        final width =
            (constraints.maxWidth - Spacing.medium * (columns - 1)) / columns;
        return Wrap(
          spacing: Spacing.medium,
          runSpacing: Spacing.medium,
          children: [
            for (final (index, item) in items.indexed)
              SizedBox(width: width, child: _card(context, ref, item, index)),
          ],
        );
      },
    );
  }

  Widget _card(
    BuildContext context,
    WidgetRef ref,
    ServiceItem item,
    int index,
  ) => MarkFrame(
    key: ValueKey(item.content.origin),
    id: item.content.origin,
    child: FileCard(
      key: ValueKey('plan-files-$index'),
      content: item.content,
      isLive: ref.watch(
        projectionProvider.select(
          (state) => isLiveIn(state, item.content.origin),
        ),
      ),
      onOpen: () => unawaited(openItem(context, item.content)),
      onPlay: () => unawaited(playItem(context, item.content)),
      onRemove: () => removeItem(ref, item, index),
    ),
  );

  Future<void> _pick(WidgetRef ref) async {
    final imports = ref.read(fileImportProvider.notifier);
    await imports.add(await ref.read(pickFilesProvider)());
  }
}
