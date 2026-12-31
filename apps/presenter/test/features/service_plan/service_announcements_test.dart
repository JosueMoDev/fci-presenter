import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/output/output_view.dart';

import '../../support/fake_display_gateway.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

void main() {
  final offering = keyed('plan-offering');

  Future<ServiceApp> openAnnouncements(WidgetTester tester) async {
    final app = ServiceApp();
    await app.open(tester);
    await openStep(tester, ServiceStep.announcements);
    return app;
  }

  Future<void> add(
    WidgetTester tester,
    String text, [
    AnnouncementKind? kind,
  ]) async {
    if (kind != null) {
      await tapAndSettle(tester, keyed('announcement-kind-${kind.name}'));
    }
    await write(tester, 'announcement-text', text);
    await tapAndSettle(tester, keyed('add-announcement'));
  }

  testWidgets('CA-15 the offering is always there and cannot be removed', (
    tester,
  ) async {
    final app = await openAnnouncements(tester);

    expect(inside(offering, find.text('Ofrendas y diezmos')), findsOneWidget);
    expect(inside(offering, find.text('Siempre')), findsOneWidget);
    expect(
      inside(offering, find.byTooltip('Quitar del servicio')),
      findsNothing,
    );
    expect(keyed('announcement-kind-offering'), findsNothing);

    await projectRow(tester, offering);
    expect(app.liveText, 'Ofrendas y diezmos');
    expect(inside(offering, find.text('En vivo')), findsOneWidget);
  });

  testWidgets('CA-16 CA-17 CA-18 each kind is kept and shown in the list', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final app = await openAnnouncements(tester);
    app.gateway.connect([hall]);
    await tester.pumpAndSettle();
    await app.container.read(outputsProvider.notifier).toggle(hall);
    await tester.pumpAndSettle();
    final cases = {
      AnnouncementKind.notice: ('Aviso', LineIcons.megaphone),
      AnnouncementKind.birthday: ('Cumpleaños', LineIcons.cake),
      AnnouncementKind.christmas: ('Navidad', LineIcons.snowflake),
    };

    for (final (index, MapEntry(key: kind, value: (label, icon)))
        in cases.entries.indexed) {
      await add(tester, 'Mensaje $label', kind);
      expect(app.announcements.all.last.kind, kind);

      final row = planRow(ServiceSection.announcements, index);
      expect(inside(row, find.text(label)), findsOneWidget);
      expect(inside(row, lineIcon(icon)), findsOneWidget);
      expect(inside(row, find.text('Solo este culto')), findsOneWidget);

      await projectRow(tester, row);
      expect(tester.takeException(), isNull);
      expect(app.liveText, 'Mensaje $label');
      expect(
        inside(find.byType(OutputView).first, find.byType(LineIcon)),
        findsNothing,
      );
    }
  });

  testWidgets('CA-17 without choosing it is a notice', (tester) async {
    final app = await openAnnouncements(tester);
    await add(tester, 'Reunión de jóvenes');

    expect(app.announcements.all.single.kind, AnnouncementKind.notice);
  });

  testWidgets('CA-17 empty or repeated ones are not added', (tester) async {
    final app = await openAnnouncements(tester);
    for (final text in ['  ', 'Retiro', 'Retiro', ' retiro ']) {
      await add(tester, text);
    }
    await add(tester, 'Ofrendas y diezmos');

    expect(app.announcements.all.map((item) => item.text), ['Retiro']);
    expect(app.service.plan.items, hasLength(1));
  });

  testWidgets('CA-22 removing a live one leaves only the background', (
    tester,
  ) async {
    final app = await openAnnouncements(tester);
    await add(tester, 'Retiro');
    final row = planRow(ServiceSection.announcements, 0);
    await projectRow(tester, row);

    await removeRow(tester, row);

    expect(app.live, const ProjectionState());
    expect(app.service.plan.items, isEmpty);
    expect(offering, findsOneWidget);
  });

  testWidgets('CA-20 one added from Anuncios appears here', (tester) async {
    final app = ServiceApp(
      announcements: const [
        Announcement(id: 'n', title: 'Retiro', text: 'Pronto'),
      ],
    );
    await app.open(tester);
    await openSection(tester, 'announcements');
    await tapAndSettle(
      tester,
      inside(keyed('open-n'), find.byTooltip('Agregar al servicio')),
    );
    await openSection(tester, 'service');
    await openStep(tester, ServiceStep.announcements);

    expect(
      inside(planRow(ServiceSection.announcements, 0), find.text('Retiro')),
      findsOneWidget,
    );
  });
}
