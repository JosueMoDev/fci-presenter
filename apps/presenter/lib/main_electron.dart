import 'package:display/electron_js.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/electron/run_electron_operator.dart';
import 'package:presenter/bootstrap/electron/run_electron_output.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final shell = JsShell();
  final isOutput = Uri.base.queryParameters['role'] == 'output';
  await (isOutput ? runElectronOutput(shell) : runElectronOperator(shell));
}
