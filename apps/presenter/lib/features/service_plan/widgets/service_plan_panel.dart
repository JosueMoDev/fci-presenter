import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/panel_card.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/widgets/service_plan_actions.dart';
import 'package:presenter/features/service_plan/widgets/service_section_list.dart';

class ServicePlanPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => PanelCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Text(
            'Mi servicio',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const Divider(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.small),
            child: CustomScrollView(
              primary: false,
              slivers: [
                const SliverToBoxAdapter(
                  child: SizedBox(height: Spacing.small),
                ),
                for (final section in ServiceSection.values)
                  ServiceSectionList(section: section),
              ],
            ),
          ),
        ),
        const Divider(),
        const ServicePlanActions(),
      ],
    ),
  );
}
