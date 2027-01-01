import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/icon_tile.dart';
import 'package:presenter/design_system/inset_box.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class QuestionDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.content,
    required this.actions,
    this.icon,
    this.detail,
    this.width = _width,
    this.sideAction,
    super.key,
  });

  new message({
    required LineIcons this.icon,
    required this.title,
    required String message,
    required this.actions,
    super.key,
  }) : detail = null,
       width = _width,
       sideAction = null,
       content = InsetBox(child: Text(message, style: _messageStyle));

  static const double _width = 522;
  static const double _radius = 20;
  static const double _iconSize = 48;
  static const double _headerGap = 14;
  static const double _footerPadding = 15;
  static const _messageStyle = TextStyle(fontSize: 14, height: 20 / 14);

  final LineIcons? icon;
  final String title;
  final String? detail;
  final Widget content;
  final List<Widget> actions;
  final double width;
  final Widget? sideAction;

  @override
  Widget build(BuildContext context) => AlertDialog(
    semanticLabel: title,
    backgroundColor: context.palette.panel,
    clipBehavior: Clip.antiAlias,
    contentPadding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(_radius),
    ),
    content: SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.large,
              Spacing.large,
              Spacing.large,
              0,
            ),
            child: _header(context),
          ),
          Flexible(
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(
                Spacing.large,
                Spacing.large - Spacing.small / 2,
                Spacing.large,
                Spacing.large,
              ),
              child: content,
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.large,
              vertical: _footerPadding,
            ),
            child: Row(
              children: [
                ?sideAction,
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: Spacing.small,
                    runSpacing: Spacing.small,
                    children: actions,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Row(
    spacing: _headerGap,
    children: [
      if (icon case final icon?) IconTile(icon, size: _iconSize),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (detail case final detail?)
              Text(
                detail,
                style: TextStyle(
                  color: context.palette.mutedText,
                  fontSize: 14,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
