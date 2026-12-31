import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/editor/delete_content.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/add_to_service.dart';

Markable markableContent(
  BuildContext context,
  ProjectableContent content, {
  Fragment? fragment,
}) {
  final projected = fragment ?? content.fragments.firstOrNull;
  return Markable(
    id: content.origin,
    onOpen: () => ProviderScope.containerOf(
      context,
      listen: false,
    ).read(openContentProvider.notifier).open(content),
    onProject: projected == null
        ? null
        : () => openAndProject(context, content, projected),
    onAdd: () => addToService(context, content),
    onRemove: () => unawaited(confirmAndDelete(context, content)),
  );
}

void openAndProject(
  BuildContext context,
  ProjectableContent content,
  Fragment fragment,
) {
  final container = ProviderScope.containerOf(context, listen: false);
  container.read(openContentProvider.notifier).open(content);
  container.read(projectionProvider.notifier).project(content, fragment);
}
