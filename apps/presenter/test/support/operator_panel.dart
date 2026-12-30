import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/output/output_view.dart';

import 'fake_bible.dart';
import 'fake_display_gateway.dart';
import 'fake_repositories.dart';

final Song longSongEntity = _songWith(12, id: 'song', title: 'Doce');
final Song shortSongEntity = _songWith(3, id: 'short', title: 'Tres');
final ProjectableContent longSong = longSongEntity.toProjectable();
final ProjectableContent shortSong = shortSongEntity.toProjectable();

Song _songWith(int lines, {required String id, required String title}) => Song(
  id: id,
  title: title,
  lyrics: [
    for (var number = 1; number <= lines; number++) '$title, texto $number',
  ].join('\n\n'),
);

Widget withSampleContents(Widget child, {DisplayGateway? gateway}) =>
    ProviderScope(
      overrides: [
        ...FakeBible().overrides,
        displayGatewayProvider.overrideWithValue(
          gateway ?? (FakeDisplayGateway()..connect([hall])),
        ),
        servicePlanRepositoryProvider.overrideWithValue(
          FakeServicePlanRepository(),
        ),
        songRepositoryProvider.overrideWithValue(
          FakeSongRepository([longSongEntity, shortSongEntity]),
        ),
        announcementRepositoryProvider.overrideWithValue(
          FakeAnnouncementRepository(),
        ),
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
  await openSection(tester, 'songs');
  await openContent(tester, longSong);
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

Future<void> openSection(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(ValueKey('section-$name')));
  await tester.pumpAndSettle();
}

Future<void> openServiceStep(WidgetTester tester, ServiceStep step) async {
  await tester.tap(find.byKey(ValueKey('service-step-${step.name}')));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.text('Volver'));
  await tester.pumpAndSettle();
}

Future<void> openContent(
  WidgetTester tester,
  ProjectableContent content,
) async {
  final back = find.text('Volver');
  if (back.evaluate().isNotEmpty) await tapOn(tester, back);
  await tapOn(tester, find.byKey(ValueKey('open-${content.origin.id}')));
}

Future<void> press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  String? character,
}) async {
  await tester.sendKeyEvent(key, character: character);
  await tester.pump();
}

Future<void> pressHideText(WidgetTester tester, {int repeats = 0}) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyDownEvent(LogicalKeyboardKey.backspace);
  for (var repeat = 0; repeat < repeats; repeat++) {
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.backspace);
  }
  await tester.sendKeyUpEvent(LogicalKeyboardKey.backspace);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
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

Finder lineIcon(LineIcons icon) => find.byWidgetPredicate(
  (widget) => widget is LineIcon && widget.icon == icon,
);
