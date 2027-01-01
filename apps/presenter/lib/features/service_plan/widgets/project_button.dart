import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/widgets/play_control.dart';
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
      child: content == null
          ? _button(key, (label: label, icon: LineIcons.play, onPressed: null))
          : PlayControl(
              content: content,
              label: label,
              builder: (_, action) => _button(key, action),
            ),
    ),
    ProjectToButton(content: content),
  ],
);

Widget _button(
  Key key,
  ({String label, LineIcons icon, VoidCallback? onPressed}) action,
) => OutlinedButton.icon(
  key: key,
  onPressed: action.onPressed,
  icon: LineIcon(action.icon, size: 18),
  label: Text(action.label),
);
