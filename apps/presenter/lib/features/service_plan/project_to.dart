import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/widgets/project_to_dialog.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';

const _minOutputs = 2;

bool canChooseOutput(OutputsState outputs) =>
    outputs.projecting.length >= _minOutputs;

Future<void> chooseAndProject(
  BuildContext context,
  ProjectableContent content,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (!canChooseOutput(container.read(outputsProvider))) return;
  final target = await askWhereToProject(context, title: content.title);
  if (target == null || !context.mounted) return;
  switch (target.outputId) {
    case null:
      await projectItem(context, content, releasesApart: true);
    case final outputId:
      await projectItemIn(context, content, outputId);
  }
}
