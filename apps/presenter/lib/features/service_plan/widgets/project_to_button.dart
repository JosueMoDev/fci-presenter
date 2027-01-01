import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/service_plan/project_to.dart';

class ProjectToButton extends ConsumerWidget {
  const new({required this.content, this.fragment, super.key});

  static const double _side = 36;

  final ProjectableContent? content;
  final Fragment? fragment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = this.content;
    if (content == null ||
        !ref.watch(outputsProvider.select(canChooseOutput))) {
      return const SizedBox.shrink();
    }
    return SizedBox.square(
      dimension: Spacing.tallControlHeight,
      child: IconButton(
        tooltip: 'Proyectar en…',
        style: IconButton.styleFrom(
          fixedSize: const Size.square(_side),
          minimumSize: const Size.square(_side),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.padded,
          foregroundColor: context.palette.mutedText,
        ),
        icon: const LineIcon(LineIcons.screenPlay, size: 20),
        onPressed: () =>
            unawaited(chooseAndProject(context, content, fragment: fragment)),
      ),
    );
  }
}
