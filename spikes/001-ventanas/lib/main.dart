import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:multiview_desktop/multiview_desktop.dart';
import 'package:windows_spike/operator_screen.dart';
import 'package:windows_spike/spike_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = SpikeController();
  runMultiApp(
    home: (context, id) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: OperatorScreen(controller: controller),
    ),
    config: MultiAppConfig(
      generalParams: const MultiPlatformParams(
        animation: ViewAnimationConfig.disabled,
      ),
      macosParams: const MacosPlatformParams(saveLastWindowToReopen: false),
      mainWindowOptions: const WindowOptions(
        title: 'Operador - prototipo 001',
        size: Size(900, 760),
      ),
    ),
  );
  unawaited(_start(controller));
}

Future<void> _start(SpikeController controller) async {
  await controller.loadDisplays();
  if (!Platform.environment.containsKey('SPIKE_AUTORUN')) return;
  await Future<void>.delayed(const Duration(seconds: 2));
  final target = controller.displays.last.id;
  await controller.toggle(target);
  await controller.measureLatency();
  await controller.measureMemory(target);
}
