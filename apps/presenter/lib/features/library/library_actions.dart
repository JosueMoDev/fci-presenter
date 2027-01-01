import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/editor/delete_content.dart';
import 'package:presenter/features/marking/markable.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/add_to_service.dart';

Markable markableSong(BuildContext context, SongMatch match) {
  final song = match.song;
  return Markable(
    id: ContentOrigin(module: Song.module, id: song.id),
    onOpen: () => ProviderScope.containerOf(
      context,
      listen: false,
    ).read(openContentProvider.notifier).open(song.toProjectable()),
    onProject: () {
      final content = song.toProjectable();
      final fragment = content.fragments[match.lineIndex ?? 0];
      openAndProject(context, content, fragment);
    },
    onAdd: () => addToService(context, song.toProjectable()),
    onRemove: () => unawaited(confirmAndDelete(context, song.toProjectable())),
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
