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
  ProjectableContent content, {
  Fragment? fragment,
}) => chooseAndProjectLatest(context, () => content, fragment: fragment);

Future<bool> chooseAndProjectLatest(
  BuildContext context,
  ProjectableContent Function() latest, {
  Fragment? fragment,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (!canChooseOutput(container.read(outputsProvider))) return false;
  final target = await askWhereToProject(context, title: latest().title);
  if (target == null || !context.mounted) return false;
  if (target.outputId case final outputId?) {
    return await projectItemIn(context, latest(), outputId, fragment: fragment);
  }
  return await projectItem(
    context,
    latest(),
    fragment: fragment,
    releasesApart: true,
  );
}
