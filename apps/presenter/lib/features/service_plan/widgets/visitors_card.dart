import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/live_service.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/service_plan/visitors_open_notifier.dart';
import 'package:presenter/features/service_plan/widgets/entry_form.dart';
import 'package:presenter/features/service_plan/widgets/service_row.dart';
import 'package:presenter/features/service_plan/widgets/service_text_field.dart';
import 'package:presenter/features/service_plan/widgets/visitor_names.dart';
import 'package:presenter/features/service_plan/widgets/visitors_pace_picker.dart';

class VisitorsCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitors = ref.watch(
      servicePlanProvider.select((state) => state.plan.visitors),
    );
    final toggle = ref.read(visitorsOpenProvider.notifier).toggle;
    final hasNames = visitors.names.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ServiceRow(
          key: const ValueKey('plan-visitors'),
          title: 'Bienvenidas y listas',
          subtitle: hasNames ? null : 'Escribe un texto para proyectar',
          note: hasNames ? _countOf(visitors) : null,
          leading: const LineIcon(LineIcons.party, size: 20),
          isLive: ref.watch(
            projectionProvider.select(
              (state) => isLiveIn(state, Visitors.origin),
            ),
          ),
          content: visitors.toProjectable(),
          canProject: hasNames,
          onOpen: toggle,
          onEdit: toggle,
        ),
        if (ref.watch(visitorsOpenProvider)) _details(ref, visitors),
      ],
    );
  }

  Widget _details(WidgetRef ref, Visitors visitors) => Padding(
    padding: const EdgeInsets.all(Spacing.medium),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.medium,
      children: [
        ServiceTextField(
          label: 'Mensaje',
          fieldKey: const ValueKey('visitors-message'),
          text: visitors.message,
          onChanged: (message) {
            if (message.trim().isEmpty) return;
            _change(ref, (visitors) => visitors.copyWith(message: message));
          },
        ),
        VisitorsPacePicker(passesAlone: visitors.passesAlone),
        EntryForm(
          fieldKey: const ValueKey('visitor-text'),
          buttonKey: const ValueKey('add-visitor'),
          hint: 'Escribe un texto, o pega varios',
          onAdd: (written) =>
              _change(ref, (visitors) => visitors.withNamesFrom(written))
              ? null
              : 'Ese texto ya está en la lista.',
        ),
        if (visitors.names.isNotEmpty)
          VisitorNames(
            names: visitors.names,
            onChange: (index, name) =>
                _change(ref, (visitors) => visitors.withName(index, name)),
            onRemove: (index) =>
                _change(ref, (visitors) => visitors.withoutName(index)),
          ),
      ],
    ),
  );

  bool _change(WidgetRef ref, Visitors Function(Visitors visitors) edit) {
    final before = ref.read(servicePlanProvider).plan.visitors;
    final after = edit(before);
    if (after == before) return false;
    unawaited(ref.read(servicePlanProvider.notifier).writeVisitors(after));
    return true;
  }

  String _countOf(Visitors visitors) {
    final count = visitors.names.length;
    final names = count == 1 ? '1 texto' : '$count textos';
    return visitors.pageCount > 1
        ? '$names, ${visitors.pageCount} pantallas'
        : names;
  }
}
