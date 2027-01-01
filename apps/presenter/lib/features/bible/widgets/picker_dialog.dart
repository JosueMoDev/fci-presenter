import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';

class PickerDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.side,
    required this.child,
    this.subtitle,
    this.leading,
    this.footer,
    super.key,
  });

  final String title;
  final Widget child;
  final String? subtitle;
  final Widget? leading;
  final Widget? footer;
  final Widget side;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.palette.panel,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Spacing.panelRadius),
    ),
    child: SizedBox(
      width: 800,
      height: 700,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 280,
            child: Material(color: context.palette.raised, child: side),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.large,
                Spacing.large,
                Spacing.large,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Spacing.medium,
                children: [
                  Row(
                    children: [
                      ?leading,
                      Expanded(child: _heading(context)),
                      IconButton(
                        tooltip: 'Cerrar',
                        icon: const LineIcon(LineIcons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  Expanded(child: child),
                  ?footer,
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _heading(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      if (subtitle case final subtitle?)
        Text(subtitle, style: TextStyle(color: context.palette.mutedText)),
    ],
  );
}
