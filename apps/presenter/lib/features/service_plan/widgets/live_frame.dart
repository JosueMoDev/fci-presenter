import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/spacing.dart';

class LiveFrame extends StatelessWidget {
  const new({required this.isLive, required this.child, this.onTap, super.key});

  final bool isLive;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Spacing.controlRadius);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isLive ? context.palette.positive : context.palette.border,
        ),
      ),
      child: Material(
        color: context.palette.raised,
        borderRadius: radius,
        child: InkWell(
          canRequestFocus: false,
          borderRadius: radius,
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}

class LiveLabel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'En vivo',
    style: TextStyle(fontSize: 13, color: context.palette.positive),
  );
}
