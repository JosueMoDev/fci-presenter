import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

void addToService(BuildContext context, ProjectableContent content) {
  final container = ProviderScope.containerOf(context, listen: false);
  unawaited(container.read(servicePlanProvider.notifier).add(content));
  final plan = container.read(servicePlanProvider).plan;
  final holder =
      plan.holderOf(content) ??
      plan.items
          .map((item) => item.content)
          .where((added) => added.origin == content.origin)
          .firstOrNull;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          holder == null
              ? 'No se pudo agregar al servicio.'
              : 'En Mi servicio: ${holder.title}',
        ),
      ),
    );
}
