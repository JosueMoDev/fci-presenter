import 'package:material_ui/material_ui.dart';
import 'package:multiview_desktop/multiview_desktop.dart';
import 'package:video_spike/mac_outputs.dart';
import 'package:video_spike/panel_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final outputs = MacOutputs();
  runMultiApp(
    home: (_, _) => PanelApp(outputs: outputs),
    config: MultiAppConfig(
      generalParams: const MultiPlatformParams(
        animation: ViewAnimationConfig.disabled,
      ),
      macosParams: const MacosPlatformParams(saveLastWindowToReopen: false),
      mainWindowOptions: const WindowOptions(
        title: 'Prueba de video',
        size: Size(1000, 820),
      ),
    ),
  );
}
