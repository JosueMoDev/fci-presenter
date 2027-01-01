import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/projection/apart_outputs_notifier.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/output/output_animation.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/output_cards.dart';
import '../../support/service_app.dart';

void main() {
  final switcher = keyed('animation-switch');
  final chooser = keyed('choose-animation');
  final dialog = keyed('animations');
  final layer = find.byType(OutputAnimation);

  Finder option(OccasionAnimation animation) =>
      keyed('animation-${animation.name}');

  Future<ServiceApp> open(
    WidgetTester tester, {
    Size window = const Size(1440, 900),
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final app = ServiceApp();
    await app.open(tester, window: window);
    app.gateway.connect([hall]);
    await tester.pumpAndSettle();
    return app;
  }

  OccasionAnimation? shown(ServiceApp app) =>
      app.container.read(liveAnimationProvider);

  OccasionAnimation chosen(ServiceApp app) =>
      app.container.read(settingsProvider).animation;

  testWidgets('042 CA-01 the button puts it and takes it away', (tester) async {
    final app = await open(tester);
    await openSection(tester, 'songs');
    await tapAndSettle(tester, keyed('open-praise'));
    await tapAndSettle(tester, lineTile(2));
    final live = app.live;
    expect(inside(switcher, find.text('Confeti')), findsOneWidget);
    expect(layer, findsNothing);

    await tapAndSettle(tester, switcher);
    expect(tester.widget<OutputAnimation>(layer).animation, chosen(app));
    expect(app.live, live);

    await tapAndSettle(tester, switcher);
    expect(layer, findsNothing);
    expect(app.live, live);
  });

  testWidgets('042 CA-04 looking and canceling changes nothing', (
    tester,
  ) async {
    final app = await open(tester);
    for (final leave in [
      () => tapAndSettle(tester, find.text('Cancelar')),
      () => tapKey(tester, escapeKey),
    ]) {
      await tapAndSettle(tester, chooser);
      await tapAndSettle(tester, option(OccasionAnimation.balloons));
      expect(shown(app), isNull);
      await leave();

      expect(dialog, findsNothing);
      expect(shown(app), isNull);
      expect(chosen(app), OccasionAnimation.confetti);
    }
  });

  testWidgets('042 CA-05 Poner replaces the one that was on', (tester) async {
    final app = await open(tester);
    await tapAndSettle(tester, switcher);
    await tapAndSettle(tester, chooser);
    await tapAndSettle(tester, option(OccasionAnimation.balloons));
    expect(shown(app), OccasionAnimation.confetti);

    await tapAndSettle(tester, find.text('Poner'));

    expect(dialog, findsNothing);
    expect(shown(app), OccasionAnimation.balloons);
    expect(inside(switcher, find.text('Globos')), findsOneWidget);
  });

  testWidgets('042 CA-06 the window has the eleven with a sample', (
    tester,
  ) async {
    await open(tester);
    await tapAndSettle(tester, chooser);

    for (final animation in OccasionAnimation.values) {
      expect(
        tester
            .widget<OutputAnimation>(inside(option(animation), layer))
            .animation,
        animation,
      );
    }
    expect(OccasionAnimation.values, hasLength(11));
    expect(find.text('Palmas'), findsNothing);
  });

  testWidgets('042 CA-08 finishing turns it off and keeps the choice', (
    tester,
  ) async {
    final app = await open(tester);
    await app.container
        .read(animationSwitchProvider.notifier)
        .show(OccasionAnimation.stars);

    await app.container.read(servicePlanProvider.notifier).finish();
    await tester.pumpAndSettle();

    expect(shown(app), isNull);
    expect(chosen(app), OccasionAnimation.stars);
  });

  testWidgets('042 CA-07 clearing the screens keeps it', (tester) async {
    final app = await open(tester);
    await tapAndSettle(tester, switcher);
    await tapAndSettle(tester, find.text('Limpiar'));
    expect(layer, findsOneWidget);
    await tapAndSettle(tester, find.text('Solo fondo'));
    expect(layer, findsOneWidget);
    expect(shown(app), OccasionAnimation.confetti);
  });

  testWidgets('042 CA-09 an output apart does not show it', (tester) async {
    final app = await open(tester);
    await tapAndSettle(tester, switcher);
    final content = praise.toProjectable();
    await app.container.read(outputsProvider.notifier).toggle(hall);
    app.container
        .read(apartOutputsProvider.notifier)
        .project(hall.id, content, content.fragments.first);
    await tester.pumpAndSettle();
    expect(inside(outputStage(hall.id), layer), findsNothing);

    app.container.read(apartOutputsProvider.notifier).release(hall.id);
    await tester.pumpAndSettle();
    expect(layer, findsOneWidget);
  });

  testWidgets('042 CA-12 it is chosen with the keyboard', (tester) async {
    final app = await open(tester);
    const right = LogicalKeyboardKey.arrowRight;
    await tapAndSettle(tester, chooser);
    await tapKey(tester, down);
    await tapKey(tester, right);
    await tapKey(tester, up);
    await tapKey(tester, up);
    await tapKey(tester, enter);

    expect(dialog, findsNothing);
    expect(shown(app), OccasionAnimation.snow);
  });

  testWidgets('042 CA-12 the reader says which one and if it is on', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    for (final isOn in [false, true]) {
      expect(
        tester.getSemantics(switcher),
        isSemantics(
          label: 'Animación\nConfeti',
          isButton: true,
          hasToggledState: true,
          isToggled: isOn,
        ),
      );
      await tapAndSettle(tester, switcher);
    }
    semantics.dispose();
  });

  testWidgets('042 the longest name keeps the card in one row', (tester) async {
    final app = await open(tester, window: desktopWindow);
    await app.container
        .read(animationSwitchProvider.notifier)
        .show(OccasionAnimation.fireworks);
    await tester.pumpAndSettle();

    final swatch = tester.getCenter(keyed('background-image'));
    expect(tester.getCenter(switcher).dy, swatch.dy);
  });

  testWidgets('042 it fits a narrow window', (tester) async {
    await open(tester, window: narrowWindow);
    await tapAndSettle(tester, chooser);
    await tapAndSettle(tester, option(OccasionAnimation.blueAndWhite));
    await tapAndSettle(tester, find.text('Poner'));

    expect(tester.takeException(), isNull);
    expect(inside(switcher, find.text('Azul y blanco')), findsOneWidget);
  });
}
