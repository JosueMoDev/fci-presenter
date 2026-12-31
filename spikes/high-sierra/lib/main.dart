import 'package:high_sierra_spike/operator_screen.dart';
import 'package:high_sierra_spike/output_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final isOutput = Uri.base.queryParameters['role'] == 'output';
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Inter'),
      home: isOutput ? const OutputScreen() : const OperatorScreen(),
    ),
  );
}
