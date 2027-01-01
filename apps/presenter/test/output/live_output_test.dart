import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/live_output.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';
import 'package:presenter/output/output_view.dart';

import '../support/fake_display_gateway.dart';
import '../support/fake_repositories.dart';
import '../support/operator_panel.dart';

void main() {
  testWidgets('an output window follows the operator panel', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 1400);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        displayGatewayProvider.overrideWithValue(FakeDisplayGateway()),
        servicePlanRepositoryProvider.overrideWithValue(
          FakeServicePlanRepository(),
        ),
        songRepositoryProvider.overrideWithValue(
          FakeSongRepository([longSongEntity]),
        ),
      ],
    );
    addTearDown(container.dispose);
    Widget sharing(Widget child) =>
        UncontrolledProviderScope(container: container, child: child);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            Expanded(flex: 4, child: sharing(const PresenterApp())),
            Expanded(child: sharing(const LiveOutput(outputId: 'monitor'))),
          ],
        ),
      ),
    );
    await tester.pump();
    await openSection(tester, 'songs');
    await openContent(tester, longSong);
    await tapOn(tester, lineTile(2));

    final window = find.descendant(
      of: find.byType(LiveOutput),
      matching: find.byType(OutputView),
    );
    expect(
      tester.widget<OutputView>(window).state.liveFragment,
      longSong.fragments[1],
    );

    container
        .read(outputBackgroundProvider.notifier)
        .select(OutputBackgroundStyle.sunset);
    await tester.pump();
    expect(
      tester.widget<OutputView>(window).background,
      OutputBackgroundStyle.sunset,
    );
  });
}
