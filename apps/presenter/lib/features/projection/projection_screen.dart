import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/library/library_panel.dart';
import 'package:presenter/features/projection/widgets/content_panel.dart';
import 'package:presenter/features/projection/widgets/live_panel.dart';
import 'package:presenter/features/projection/widgets/projection_shortcuts.dart';
import 'package:presenter/features/service_plan/widgets/service_plan_panel.dart';
import 'package:presenter/features/themes/widgets/background_picker.dart';

class ProjectionScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ProjectionScreen> createState() => _ProjectionScreenState();
}

class _ProjectionScreenState extends State<ProjectionScreen> {
  static const double _libraryWidth = 300;
  static const double _planWidth = 280;
  static const double _minWidthWithPlan = 1100;

  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
          _searchFocus.requestFocus,
      const SingleActivator(LogicalKeyboardKey.keyK, control: true):
          _searchFocus.requestFocus,
    },
    child: Scaffold(
      body: ProjectionShortcuts(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Spacing.medium,
              children: [
                SizedBox(
                  width: _libraryWidth,
                  child: LibraryPanel(searchFocus: _searchFocus),
                ),
                const Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: Spacing.medium,
                      children: [
                        LivePanel(),
                        ContentPanel(),
                        BackgroundPicker(),
                      ],
                    ),
                  ),
                ),
                if (constraints.maxWidth >= _minWidthWithPlan)
                  const SizedBox(width: _planWidth, child: ServicePlanPanel()),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
