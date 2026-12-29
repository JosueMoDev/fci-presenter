import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/announcements/day_text.dart';

import '../../support/fake_repositories.dart';
import '../../support/library_app.dart';
import '../../support/operator_panel.dart';

final _retreat = Announcement(
  id: 'retreat',
  title: 'Retiro',
  text: 'Uno\n\nDos',
  expiresOn: DateTime(2027, 1, 10),
);

Future<void> _openAnnouncements(WidgetTester tester) async {
  await tapOn(tester, find.byKey(const ValueKey('section-announcements')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('creates an announcement with several lines and a last day', (
    tester,
  ) async {
    final announcements = FakeAnnouncementRepository();
    await pumpLibraryApp(tester, announcements: announcements);
    await _openAnnouncements(tester);
    await tapText(tester, 'Nuevo anuncio');

    await fillEditor(tester, {
      'title': 'Retiro',
      'text': 'Uno\n\nDos',
      'last-day': '31/02/2027',
    });
    await tapText(tester, 'Guardar');
    expect(find.textContaining('Escribe la fecha así'), findsOneWidget);

    await fillEditor(tester, {'last-day': '10/01/2027'});
    await tapText(tester, 'Guardar');

    expect(announcements.all.single.expiresOn, DateTime(2027, 1, 10));
    expect(lineTile(2), findsOneWidget);
    expect(liveText(tester), isNull);
  });

  testWidgets('duplicating keeps the original', (tester) async {
    final announcements = FakeAnnouncementRepository([_retreat]);
    await pumpLibraryApp(
      tester,
      announcements: announcements,
      now: DateTime(2027),
    );
    await _openAnnouncements(tester);
    await tapText(tester, 'Retiro');

    await tapText(tester, 'Duplicar');
    expect(find.text('10/01/2027'), findsOneWidget);
    await tapText(tester, 'Guardar');

    expect(announcements.all.first, _retreat);
    expect(announcements.all.last.title, 'Retiro (copia)');
    expect(announcements.all, hasLength(2));
  });

  testWidgets('expired announcements move to the archive', (tester) async {
    Future<void> pumpOn(DateTime day) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpLibraryApp(
        tester,
        announcements: FakeAnnouncementRepository([_retreat]),
        now: day,
      );
      await _openAnnouncements(tester);
    }

    await pumpOn(DateTime(2027, 1, 10, 20));
    expect(find.text('ARCHIVADOS'), findsNothing);

    await pumpOn(DateTime(2027, 1, 11));
    expect(find.text('ARCHIVADOS'), findsOneWidget);
    expect(find.text('Retiro'), findsOneWidget);
  });

  test('reads only real days', () {
    expect(parseDay(' 5/3/2027 '), DateTime(2027, 3, 5));
    expect(dayText(DateTime(2027, 3, 5)), '05/03/2027');
    for (final text in ['31/02/2027', '2027-03-05', '5/13/2027', 'hoy']) {
      expect(parseDay(text), isNull, reason: text);
    }
  });
}
