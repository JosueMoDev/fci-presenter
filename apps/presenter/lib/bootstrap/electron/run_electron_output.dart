import 'package:display/electron.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/electron/bundle_files.dart';
import 'package:presenter/bootstrap/electron/electron_output.dart';

Future<void> runElectronOutput(Shell shell) async {
  await loadSerifFont();
  runApp(
    WidgetsApp(
      color: const Color(0xFF000000),
      debugShowCheckedModeBanner: false,
      builder: (_, _) =>
          ElectronOutput(shell: shell, loadImage: readStoredImage),
    ),
  );
}
