import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/features/library/library_section.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';

import '../../support/library_app.dart';
import '../../support/marks.dart';
import '../../support/operator_panel.dart';
import '../../support/service_app.dart';

const _retreat = Announcement(id: 'n', title: 'Retiro', text: 'Retiro');

void main() {
  final offering = keyed('plan-offering');
  final row = planRow(ServiceSection.announcements, 0);

  Future<ServiceApp> openAnnouncements(
    WidgetTester tester, {
    Announcement? saved,
  }) async {
    final app = ServiceApp(
      plan: saved == null
          ? const ServicePlan()
          : const ServicePlan().add(saved.toProjectable()),
      announcements: [?saved],
    );
    await app.open(tester);
    await openStep(tester, ServiceStep.announcements);
    return app;
  }

  Future<void> add(WidgetTester tester, String text) async {
    await write(tester, 'announcement-text', text);
    await tapAndSettle(tester, keyed('add-announcement'));
  }

  Future<void> edit(WidgetTester tester, String text) async {
    await tapAndSettle(tester, inside(row, find.text('Retiro')));
    await tapText(tester, 'Editar');
    await fillEditor(tester, {'text': text});
    await tapKey(tester, LogicalKeyboardKey.keyS, holding: command);
  }

  test('041 CA-01 there is no tab for the announcements', () {
    expect(LibrarySection.values.map((section) => section.label), [
      'Música',
      'Biblia',
      'Mi servicio',
      'Ajustes',
    ]);
  });

  testWidgets('041 CA-02 a written one is listed without choosing a kind', (
    tester,
  ) async {
    final app = await openAnnouncements(tester);
    final live = app.live;
    for (final kind in ['Aviso', 'Cumpleaños', 'Navidad']) {
      expect(find.text(kind), findsNothing);
    }
    await add(tester, 'Reunión de jóvenes');

    expect(inside(row, find.text('Reunión de jóvenes')), findsOneWidget);
    expect(inside(row, find.text('Solo este culto')), findsOneWidget);
    expect(inside(row, lineIcon(LineIcons.megaphone)), findsOneWidget);
    expect(app.live, live);

    await projectRow(tester, row);
    expect(app.liveText, 'Reunión de jóvenes');
  });

  testWidgets('041 CA-03 empty or repeated ones are not added', (tester) async {
    final app = await openAnnouncements(tester);
    for (final text in ['  ', 'Retiro', 'Retiro', ' retiro ']) {
      await add(tester, text);
    }
    await add(tester, 'Ofrendas y diezmos');

    expect(app.announcements.all.map((item) => item.text), ['Retiro']);
    expect(app.service.plan.items, hasLength(1));
  });

  testWidgets('041 CA-04 the offering is always there', (tester) async {
    final app = await openAnnouncements(tester, saved: _retreat);
    expect(inside(offering, find.text('Ofrendas y diezmos')), findsOneWidget);
    expect(inside(offering, find.text('Siempre')), findsOneWidget);
    expect(
      inside(offering, find.byTooltip('Quitar del servicio')),
      findsNothing,
    );
    await app.container.read(servicePlanProvider.notifier).finish();
    await tester.pumpAndSettle();

    expect(offering, findsOneWidget);
    expect(row, findsNothing);
    expect(app.service.plan.welcome, defaultWelcome);
    await projectRow(tester, offering);
    expect(app.liveText, 'Ofrendas y diezmos');
    expect(inside(offering, find.text('En vivo')), findsOneWidget);
  });

  testWidgets('041 CA-06 correcting one changes the list, not the screens', (
    tester,
  ) async {
    final app = await openAnnouncements(tester, saved: _retreat);
    await projectRow(tester, row);
    await edit(tester, 'Retiro de jóvenes\n\nEl sábado');

    expect(app.announcements.all.single.title, 'Retiro de jóvenes');
    expect(app.liveText, 'Retiro');
    expect(lineTile(2), findsOneWidget);
    await tapText(tester, 'Volver');
    expect(inside(row, find.text('Retiro de jóvenes')), findsOneWidget);
  });

  testWidgets('041 CA-06 only the text can be written', (tester) async {
    final app = await openAnnouncements(tester, saved: _retreat);
    await tapAndSettle(tester, inside(row, find.text('Retiro')));
    expect(find.text('Duplicar'), findsNothing);
    await tapText(tester, 'Editar');
    expect(keyed('editor-title'), findsNothing);
    expect(keyed('editor-last-day'), findsNothing);
    await fillEditor(tester, {'text': ' '});
    await tapText(tester, 'Guardar');

    expect(find.text('Escribe el texto del anuncio.'), findsOneWidget);
    expect(app.announcements.all, [_retreat]);
  });

  testWidgets('041 removing one deletes it, even if it is live', (
    tester,
  ) async {
    final app = await openAnnouncements(tester);
    await add(tester, 'Retiro');
    await projectRow(tester, row);
    await removeRow(tester, row);

    expect(app.live, const ProjectionState());
    expect(app.service.plan.items, isEmpty);
    expect(app.announcements.all, isEmpty);
    expect(offering, findsOneWidget);

    await add(tester, 'Retiro');
    expect(app.announcements.all, hasLength(1));
    expect(row, findsOneWidget);
  });

  testWidgets('041 CA-09 the help does not mention the tab', (tester) async {
    await openAnnouncements(tester);
    await tapKey(tester, LogicalKeyboardKey.f1);

    expect(keyed('help-service'), findsOneWidget);
    expect(keyed('help-announcements'), findsNothing);
    expect(find.text('Escribe un anuncio nuevo'), findsNothing);
  });
}
