import 'dart:async';

import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/service_item_actions.dart';
import 'package:presenter/features/service_plan/widgets/project_to_button.dart';

Widget projectButton(
  BuildContext context, {
  required Key key,
  required ProjectableContent? content,
  String label = 'Proyectar',
}) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: Spacing.small,
  children: [
    Flexible(
      child: OutlinedButton.icon(
        key: key,
        onPressed: content == null
            ? null
            : () => unawaited(projectItem(context, content)),
        icon: const LineIcon(LineIcons.play, size: 18),
        label: Text(label),
      ),
    ),
    ProjectToButton(content: content),
  ],
);
