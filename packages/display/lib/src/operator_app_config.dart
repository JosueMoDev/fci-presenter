import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

MultiAppConfig operatorAppConfig({
  required String title,
  required Future<bool> Function() confirmClose,
}) => MultiAppConfig(
  generalParams: const MultiPlatformParams(
    animation: ViewAnimationConfig.disabled,
    closeMode: CloseMode.destroy,
  ),
  macosParams: MacosPlatformParams(
    saveLastWindowToReopen: false,
    onTerminate: confirmClose,
  ),
  mainWindowOptions: WindowOptions(
    title: title,
    size: const Size(1280, 800),
    titleBarStyle: TitleBarStyle.normal,
    windowButtonVisibility: true,
  ),
);
