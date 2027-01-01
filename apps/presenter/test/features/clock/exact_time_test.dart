import 'package:core/core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/number_wheel.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/features/clock/alarm.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/output/output_clock.dart';

import '../../support/fake_assets.dart';
import '../../support/fake_display_gateway.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/real_fonts.dart';
import '../../support/service_app.dart';

class _FakeAlarm implements Alarm {
  final List<String> calls = [];
  bool fails = false;

  int get rings => calls.where((call) => call == 'ring').length;

  @override
  Future<void> ring() async {
    calls.add('ring');
    if (fails) throw Exception('sound');
  }

  @override
  Future<void> silence() async => calls.add('silence');
}

void main() {
  setUpAll(() async {
    await loadRealFonts();
    await FakeAssets.prepare();
  });

  final dialog = keyed('exact-time');
  final button = keyed('exact-time-button');
  final main = keyed('clock-main');
  final bell = keyed('clock-alarm');
  final end = find.byTooltip('Terminar el tiempo');
  final accept = inside(dialog, find.text('Listo'));

  late _FakeAlarm alarm;
  setUp(() => alarm = _FakeAlarm());

  Future<ServiceApp> open(
    WidgetTester tester, {
    int? seconds,
    Size window = const Size(1440, 900),
    List<Output> projecting = const [hall],
  }) async {
    final app = ServiceApp(time: tester.binding.clock.now, alarm: alarm);
    await app.open(tester, window: window);
    app.gateway.connect([
      hall,
      const Output(id: 'side', name: 'Lateral', width: 1920, height: 1080),
    ]);
    await tester.pumpAndSettle();
    for (final output in projecting) {
      await app.container.read(outputsProvider.notifier).toggle(output);
    }
    if (seconds != null) {
      await app.container
          .read(settingsProvider.notifier)
          .chooseExactTimer(seconds);
    }
    await tester.pumpAndSettle();
    return app;
  }

  Finder wheel(String name) => keyed('wheel-$name');

  int valueOf(WidgetTester tester, String name) =>
      tester.widget<NumberWheel>(wheel(name)).value;

  List<int> values(WidgetTester tester) => [
    for (final name in ['hours', 'minutes', 'seconds']) valueOf(tester, name),
  ];

  String shown(WidgetTester tester) =>
      tester.widget<Text>(keyed('clock-time')).data ?? '';

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    await tester.pump();
  }

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    await tester.pump(Duration(milliseconds: milliseconds));
    await tester.pump();
  }

  Future<void> type(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      await tester.sendKeyEvent(
        LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(digit)),
        character: digit,
      );
      await tester.pumpAndSettle();
    }
  }

  group('039 CA-01 CA-02', () {
    testWidgets('it opens with the chosen time', (tester) async {
      await open(tester, seconds: 3723);
      expect(shown(tester), '1:02:03');
      await tapAndSettle(tester, button);
      expect(values(tester), [1, 2, 3]);
    });

    testWidgets('with the mouse', (tester) async {
      await open(tester, seconds: 300);
      await tapAndSettle(tester, button);
      final minutes = tester.getCenter(wheel('minutes'));
      await tester.tapAt(minutes + const Offset(0, NumberWheel.rowHeight));
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'minutes'), 6);
      await tester.tapAt(minutes - const Offset(0, NumberWheel.rowHeight * 2));
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'minutes'), 4);
      await tester.tapAt(minutes);
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'minutes'), 4);

      await tester.dragFrom(
        tester.getCenter(wheel('seconds')),
        const Offset(0, NumberWheel.rowHeight * 1.5 + 20),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'seconds'), inInclusiveRange(57, 59));

      final mouse = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(tester.getCenter(wheel('hours')));
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 20)));
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'hours'), 1);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, -40)));
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'hours'), 23);
    });

    testWidgets('with the trackpad', (tester) async {
      await open(tester, seconds: 300);
      await tapAndSettle(tester, button);
      final center = tester.getCenter(wheel('minutes'));
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      await gesture.panZoomStart(center);
      for (var step = 1; step <= 10; step++) {
        await gesture.panZoomUpdate(center, pan: Offset(0, -12.0 * step));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await gesture.panZoomEnd();
      await tester.pumpAndSettle();
      expect(valueOf(tester, 'minutes'), greaterThan(5));
    });

    testWidgets('with the keyboard', (tester) async {
      final app = await open(tester, seconds: 300);
      await tapAndSettle(tester, button);
      await tapKey(tester, down);
      expect(values(tester), [0, 6, 0]);
      await type(tester, '45');
      expect(values(tester), [0, 45, 0]);
      await tapKey(tester, right);
      await tapKey(tester, up);
      expect(values(tester), [0, 45, 59]);
      await type(tester, '7');
      await type(tester, '5');
      expect(values(tester), [0, 45, 5]);
      await tapKey(tester, left);
      await tapKey(tester, left);
      await type(tester, '1');
      await tapKey(tester, enter);
      expect(dialog, findsNothing);
      expect(shown(tester), '1:45:05');
      expect(app.container.read(settingsProvider).timerSeconds, 6305);
    });

    testWidgets('it lasts exactly that', (tester) async {
      final app = await open(tester, seconds: 90);
      await press(tester, main);
      expect(app.liveText, '01:30');
      await wait(tester, 89000);
      expect(app.liveText, '00:01');
      await wait(tester, 1000);
      expect(app.liveText, '00:00');
      await press(tester, end);
      expect(shown(tester), '01:30');
    });
  });

  testWidgets('039 CA-03 CA-04 cancelling, zero and what is live', (
    tester,
  ) async {
    final app = await open(tester, seconds: 300);
    final live = app.live;
    await tapAndSettle(tester, button);
    await type(tester, '9');
    await tapAndSettle(tester, inside(dialog, find.text('Cancelar')));
    expect(shown(tester), '05:00');
    await tapAndSettle(tester, button);
    await type(tester, '0');
    expect(
      tester
          .widget<FilledButton>(inside(dialog, find.byType(FilledButton)))
          .onPressed,
      isNull,
    );
    await tapKey(tester, enter);
    expect(dialog, findsOneWidget);
    await type(tester, '8');
    await tapAndSettle(tester, accept);
    expect(shown(tester), '08:00');
    await tapAndSettle(tester, button);
    await tapKey(tester, escapeKey);
    expect(dialog, findsNothing);
    expect(shown(tester), '08:00');
    expect(app.live, live);
  });

  testWidgets('039 the ruler replaces the exact time', (tester) async {
    final app = await open(tester, seconds: 5430);
    final box = tester.getRect(keyed('clock-minutes'));
    await tester.tapAt(Offset(box.left + box.width / 3, box.center.dy));
    await tester.pumpAndSettle();
    expect(shown(tester), '20:00');
    expect(app.container.read(settingsProvider).timerSeconds, 1200);
  });

  testWidgets('039 the time cannot be opened while it counts', (tester) async {
    await open(tester);
    await press(tester, main);
    expect(button, findsNothing);
    await press(tester, end);
    expect(button, findsOneWidget);
    await press(tester, keyed('clock-stopwatch'));
    expect(button, findsNothing);
  });

  group('039 CA-06 CA-07 CA-08', () {
    testWidgets('it rings once, whatever is live', (tester) async {
      final app = await open(tester, seconds: 5);
      await press(tester, main);
      app.container
          .read(projectionProvider.notifier)
          .project(longSong, longSong.fragments.first);
      await wait(tester, 4000);
      expect(alarm.rings, 0);
      await wait(tester, 1000);
      expect(alarm.rings, 1);
      await wait(tester, 60000);
      expect(alarm.rings, 1);
      expect(app.live.liveContent, longSong);
      alarm.calls.clear();
      await press(tester, end);
      expect(alarm.calls, ['silence']);
    });

    testWidgets('the bell silences it, also while it counts', (tester) async {
      final app = await open(tester, seconds: 5);
      expect(lineIcon(LineIcons.bell), findsOneWidget);
      await press(tester, main);
      await press(tester, bell);
      expect(lineIcon(LineIcons.bellOff), findsOneWidget);
      await wait(tester, 6000);
      expect(app.liveText, '00:00');
      expect(alarm.rings, 0);
      await press(tester, end);

      await press(tester, bell);
      expect(lineIcon(LineIcons.bell), findsOneWidget);
      await press(tester, main);
      await wait(tester, 6000);
      expect(alarm.rings, 1);
      alarm.calls.clear();
      await press(tester, bell);
      expect(alarm.calls, ['silence']);
      await press(tester, end);
    });

    testWidgets('pausing, ending and the stopwatch do not ring', (
      tester,
    ) async {
      await open(tester, seconds: 5);
      await press(tester, main);
      await wait(tester, 2000);
      await press(tester, find.text('Pausar'));
      await wait(tester, 60000);
      await press(tester, end);
      await press(tester, keyed('clock-stopwatch'));
      expect(tester.widget<IconButton>(bell).onPressed, isNull);
      await press(tester, main);
      await wait(tester, 60000);
      await press(tester, end);
      expect(alarm.rings, 0);
    });

    testWidgets('a sound that fails changes nothing', (tester) async {
      final app = await open(tester, seconds: 1);
      alarm.fails = true;
      await press(tester, main);
      await wait(tester, 1000);
      expect(app.liveText, '00:00');
      expect(tester.takeException(), isNull);
      await press(tester, end);
    });
  });

  group('039 CA-11', () {
    Color? cardColor(WidgetTester tester) =>
        tester.widget<Text>(keyed('clock-time')).style?.color;

    Set<Color?> outputColors(WidgetTester tester) => {
      for (final text in tester.widgetList<RichText>(
        find.descendant(
          of: find.byType(OutputClock),
          matching: find.byType(RichText),
        ),
      ))
        text.text.style?.color,
    };

    testWidgets('the last ten seconds are red', (tester) async {
      await open(tester, seconds: 12);
      await press(tester, main);
      await wait(tester, 1000);
      expect(shown(tester), '00:11');
      expect(cardColor(tester), AppPalette.light.accent);
      expect(outputColors(tester), {const Color(0xFFFFFFFF)});
      await wait(tester, 1000);
      expect(shown(tester), '00:10');
      expect(cardColor(tester), AppPalette.light.danger);
      expect(outputColors(tester), {OutputStyle.red});
      await press(tester, main);
      expect(outputColors(tester), {OutputStyle.red});
      await press(tester, main);
      await wait(tester, 10000);
      expect(shown(tester), '00:00');
      expect(cardColor(tester), AppPalette.light.danger);
      expect(outputColors(tester), {OutputStyle.red});
      await press(tester, end);
      expect(cardColor(tester), AppPalette.light.accent);
    });

    testWidgets('the stopwatch and a chosen time are not', (tester) async {
      await open(tester, seconds: 5);
      expect(cardColor(tester), AppPalette.light.accent);
      await press(tester, keyed('clock-stopwatch'));
      await press(tester, main);
      await wait(tester, 5000);
      expect(cardColor(tester), AppPalette.light.accent);
      expect(outputColors(tester), {const Color(0xFFFFFFFF)});
      await press(tester, end);
    });
  });

  testWidgets('039 CA-09 the reader knows each wheel', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, seconds: 330);
    await tapAndSettle(tester, button);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Segundos')),
      isSemantics(
        label: 'Segundos',
        value: '30',
        increasedValue: '31',
        decreasedValue: '29',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    semantics.dispose();
  });

  for (final window in [
    narrowWindow,
    desktopWindow,
    const Size(1200, 760),
    const Size(1440, 900),
  ]) {
    testWidgets('039 it fits in $window', (tester) async {
      await open(
        tester,
        window: window,
        seconds: 86399,
        projecting: [
          hall,
          const Output(id: 'side', name: 'Lateral', width: 1920, height: 1080),
        ],
      );
      expect(tester.takeException(), isNull);
      for (final finder in [button, bell, main]) {
        expect(finder.hitTestable(), findsOneWidget);
      }
      expect(tester.getSize(keyed('clock-time')).height, greaterThan(20));
      await tapAndSettle(tester, button);
      expect(tester.takeException(), isNull);
      expect(accept.hitTestable(), findsOneWidget);
    });
  }
}
