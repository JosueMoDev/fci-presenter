import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_theme.dart';
import 'package:presenter/features/projection/projection_screen.dart';

class PresenterApp extends StatelessWidget {
  const new({super.key});

  static const title = 'FCI PRESENTER';

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: title,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: const ProjectionScreen(),
  );
}
