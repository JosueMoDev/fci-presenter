import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

void runOperatorApp({required String title, required Widget app}) {
  runMultiApp(
    home: (_, _) => app,
    config: MultiAppConfig(
      generalParams: const MultiPlatformParams(
        animation: ViewAnimationConfig.disabled,
        closeMode: CloseMode.destroy,
      ),
      macosParams: const MacosPlatformParams(saveLastWindowToReopen: false),
      mainWindowOptions: WindowOptions(
        title: title,
        size: const Size(1280, 800),
      ),
    ),
  );
}
