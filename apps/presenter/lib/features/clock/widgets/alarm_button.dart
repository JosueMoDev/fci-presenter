import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';

class AlarmButton extends ConsumerWidget {
  const new({required this.isEnabled, super.key});

  final bool isEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOn = ref.watch(
      settingsProvider.select((settings) => settings.isAlarmOn),
    );
    return IconButton(
      key: const ValueKey('clock-alarm'),
      tooltip: isOn ? 'Silenciar el aviso' : 'Aviso en silencio. Encenderlo',
      padding: EdgeInsets.zero,
      color: isOn ? context.palette.accent : context.palette.mutedText,
      onPressed: isEnabled
          ? ref.read(serviceClockProvider.notifier).toggleAlarm
          : null,
      icon: LineIcon(isOn ? LineIcons.bell : LineIcons.bellOff, size: 20),
    );
  }
}
