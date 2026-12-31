import 'package:material_ui/material_ui.dart';
import 'package:video_spike/panel_app.dart';
import 'package:video_spike/web_output_app.dart';
import 'package:video_spike/web_outputs.dart';

void main() {
  final output = Uri.base.queryParameters['salida'];
  runApp(
    output == null
        ? PanelApp(outputs: WebOutputs())
        : WebOutputApp(name: 'salida $output'),
  );
}
