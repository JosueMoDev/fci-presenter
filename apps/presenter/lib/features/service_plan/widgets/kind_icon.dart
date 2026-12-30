import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/announcement_kind_style.dart';

class KindIcon extends StatelessWidget {
  const new({required this.kind, super.key});

  static const double _side = 32;
  static const double _surfaceOpacity = 0.18;

  final AnnouncementKind kind;

  @override
  Widget build(BuildContext context) {
    final color = kind.colorIn(Theme.of(context).brightness);
    return Container(
      width: _side,
      height: _side,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: _surfaceOpacity),
        borderRadius: BorderRadius.circular(Spacing.small),
      ),
      child: Center(child: LineIcon(kind.icon, size: 20, color: color)),
    );
  }
}
