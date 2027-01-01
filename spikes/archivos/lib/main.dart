import 'package:files_spike/spike_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runMultiApp(
    home: (_, _) => const SpikeApp(),
    config: MultiAppConfig(
      generalParams: const MultiPlatformParams(
        animation: ViewAnimationConfig.disabled,
      ),
      macosParams: const MacosPlatformParams(saveLastWindowToReopen: false),
      mainWindowOptions: const WindowOptions(
        title: 'Prueba de archivos',
        size: Size(1000, 760),
      ),
    ),
  );
}
