import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/sample_providers.dart';
import 'package:presenter/output/output_view.dart';

import 'fake_display_gateway.dart';

final ProjectableContent longSong = _contentWith(12, id: 'song', title: 'Doce');
final ProjectableContent shortSong = _contentWith(
  3,
  id: 'short',
  title: 'Tres',
);

ProjectableContent _contentWith(
  int lines, {
  required String id,
  required String title,
}) => ProjectableContent(
  origin: ContentOrigin(module: 'songs', id: id),
  title: title,
  fragments: [
    for (var number = 1; number <= lines; number++)
      Fragment(id: 'line-$number', text: '$title, texto $number'),
  ],
);

Widget withSampleContents(Widget child, {DisplayGateway? gateway}) =>
    ProviderScope(
      overrides: [
        displayGatewayProvider.overrideWithValue(
          gateway ?? FakeDisplayGateway(),
        ),
        availableContentsProvider.overrideWithValue([longSong, shortSong]),
      ],
      child: child,
    );

Future<void> pumpPanel(WidgetTester tester, {DisplayGateway? gateway}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1400, 1400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    withSampleContents(const PresenterApp(), gateway: gateway),
  );
  await tester.pump();
}

ProjectionState shownState(WidgetTester tester) =>
    tester.widget<OutputView>(find.byType(OutputView).first).state;

String? liveText(WidgetTester tester) => shownState(tester).liveFragment?.text;

Finder lineTile(int number) => find.byKey(ValueKey('line-$number'));

Finder get pendingNumber => find.byKey(const ValueKey('pending-line-number'));

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
}

Future<void> openContent(WidgetTester tester, ProjectableContent content) =>
    tapOn(tester, find.byKey(ValueKey('open-${content.origin.id}')));

Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  String? character,
}) async {
  await tester.sendKeyEvent(key, character: character);
  await tester.pump();
}

Future<void> typeDigits(WidgetTester tester, String digits) async {
  for (final digit in digits.split('')) {
    await press(
      tester,
      LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(digit)),
      character: digit,
    );
  }
}

class LiveProbe extends ConsumerWidget {
  const new({super.key});

  static ProjectionState stateIn(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(LiveProbe)))
          .read(projectionProvider);

  @override
  Widget build(BuildContext context, WidgetRef ref) => const SizedBox.shrink();
}
