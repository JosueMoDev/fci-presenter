import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/visible_scroll.dart';
import 'package:presenter/features/projection/output_changes.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/widgets/live_summary.dart';
import 'package:presenter/features/projection/widgets/no_outputs.dart';
import 'package:presenter/features/projection/widgets/output_grid.dart';
import 'package:presenter/features/projection/widgets/projection_controls.dart';
import 'package:presenter/features/video/widgets/video_player_bar.dart';

class LivePanel extends ConsumerWidget {
  const new({super.key});

  static const double _summaryGap = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      outputsProvider,
      (before, after) =>
          _announce(context, outputChanges(before ?? after, after)),
    );
    final outputs = ref.watch(outputsProvider);
    return PanelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: LayoutBuilder(
              builder: (_, constraints) => VisibleScroll(
                padding: const EdgeInsets.all(Spacing.medium),
                child: outputs.connected.isEmpty
                    ? const NoOutputs()
                    : FocusTraversalGroup(
                        child: OutputGrid(
                          outputs: outputs.connected,
                          openIds: outputs.openIds,
                          availableHeight:
                              constraints.maxHeight - Spacing.medium * 2,
                        ),
                      ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              Spacing.medium,
              0,
              Spacing.medium,
              _summaryGap,
            ),
            child: LiveSummary(),
          ),
          const VideoPlayerBar(),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(Spacing.medium),
            child: ProjectionControls(),
          ),
        ],
      ),
    );
  }

  void _announce(BuildContext context, List<String> changes) {
    final view = View.of(context);
    final direction = Directionality.of(context);
    for (final change in changes) {
      unawaited(SemanticsService.sendAnnouncement(view, change, direction));
    }
  }
}
