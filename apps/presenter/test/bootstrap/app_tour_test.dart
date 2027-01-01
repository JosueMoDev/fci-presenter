import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/app_tour.dart';
import '../support/service_app.dart';

void main() {
  testWidgets('053 the visible tour goes through the whole app twice', (
    tester,
  ) async {
    final app = ServiceApp(songs: const [tourSong]);
    await app.open(tester, window: const Size(1440, 1000));
    final failures = <String>[];
    final tour = AppTour(
      container: app.container,
      hands: tester,
      pause: tester.pump,
      report: (description, {required isMet}) {
        if (!isMet) failures.add(description);
      },
      isShownOutside: () => true,
    );
    await tour.run();
    await tour.run();
    await tester.pumpAndSettle();
    expect(failures, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
