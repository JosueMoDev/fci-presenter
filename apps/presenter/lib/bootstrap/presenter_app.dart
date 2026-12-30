import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_name.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/features/projection/projection_screen.dart';

class PresenterApp extends StatelessWidget {
  const new({this.home = const ProjectionScreen(), super.key});

  static const String title = appName;

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: title,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: home,
  );
}
