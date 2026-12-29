import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/open_content_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

void openSavedContent(WidgetRef ref, ProjectableContent content) {
  ref.read(openContentProvider.notifier).open(content);
  ref.read(servicePlanProvider.notifier).refresh(content);
}
