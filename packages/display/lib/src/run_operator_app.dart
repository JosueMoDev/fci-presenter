import 'package:display/src/operator_app_config.dart';
import 'package:flutter/widgets.dart';
import 'package:multiview_desktop/multiview_desktop.dart';

void runOperatorApp({
  required String title,
  required Widget app,
  required Future<bool> Function() confirmClose,
}) {
  runMultiApp(
    home: (_, _) => app,
    config: operatorAppConfig(title: title, confirmClose: confirmClose),
  );
}
