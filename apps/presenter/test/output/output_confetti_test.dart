import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/output_confetti.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/output_view.dart';

ProjectionState _live(AnnouncementKind kind, [int line = 0]) {
  final content = Announcement(
    id: 'a',
    title: 'Fiesta',
    text: 'Uno\n\nDos',
    kind: kind,
  ).toProjectable();
  return ProjectionState(
    liveContent: content,
    liveFragment: content.fragments[line],
  );
}

void main() {
  final confetti = find.byType(OutputConfetti);

  Future<void> show(
    WidgetTester tester,
    ProjectionState state, {
    bool isAnimated = true,
  }) => tester.pumpWidget(OutputView(state: state, isAnimated: isAnimated));

  testWidgets('CA-35 a birthday has confetti behind its text', (tester) async {
    await show(tester, _live(AnnouncementKind.birthday));

    final layers = tester.widget<Stack>(find.byType(Stack).first).children;
    final behind = layers.indexWhere((layer) => layer is OutputConfetti);
    final text = layers.indexWhere((layer) => layer is OutputText);
    expect(behind, isNonNegative);
    expect(behind, lessThan(text));
    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('CA-35 another line does not restart it', (tester) async {
    await show(tester, _live(AnnouncementKind.birthday));
    final before = tester.state(confetti);

    await show(tester, _live(AnnouncementKind.birthday, 1));

    expect(tester.state(confetti), same(before));
  });

  testWidgets('CA-35 it goes away with its announcement', (tester) async {
    for (final next in [
      _live(AnnouncementKind.notice),
      _live(AnnouncementKind.christmas),
      const ProjectionState(),
    ]) {
      await show(tester, _live(AnnouncementKind.birthday));
      expect(confetti, findsOneWidget);

      await show(tester, next);
      await tester.pump();
      expect(confetti, findsNothing);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    }
  });

  testWidgets('CA-36 without animation it stays still', (tester) async {
    await show(tester, _live(AnnouncementKind.birthday), isAnimated: false);

    expect(confetti, findsOneWidget);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });
}
