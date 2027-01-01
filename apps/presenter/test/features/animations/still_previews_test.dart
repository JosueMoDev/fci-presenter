import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/animations/animation_notifier.dart';
import 'package:presenter/features/animations/widgets/animation_option.dart';
import 'package:presenter/features/projection/widgets/output_stage.dart';
import 'package:presenter/output/output_animation.dart';

const _hall = Output(id: 'hall', name: 'Sala', width: 1920, height: 1080);

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    required bool movesPreviews,
  }) async {
    final container = ProviderContainer(
      overrides: [movesPreviewsProvider.overrideWithValue(movesPreviews)],
    );
    addTearDown(container.dispose);
    container.read(animationSwitchProvider.notifier).toggle();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Center(child: SizedBox(width: 400, child: child)),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  bool isMoving(WidgetTester tester) =>
      tester.widget<OutputAnimation>(find.byType(OutputAnimation)).isAnimated;

  for (final moves in [true, false]) {
    testWidgets('042 the panel preview moves only if allowed: $moves', (
      tester,
    ) async {
      await show(
        tester,
        const OutputStage(output: _hall, isProjecting: true),
        movesPreviews: moves,
      );

      expect(isMoving(tester), moves);
      expect(tester.binding.hasScheduledFrame, moves);
    });
  }

  for (final isChosen in [true, false]) {
    testWidgets('042 with still previews an option moves if chosen: '
        '$isChosen', (tester) async {
      await show(
        tester,
        AnimationOption(
          animation: OccasionAnimation.values.first,
          isChosen: isChosen,
          onChoose: () {},
        ),
        movesPreviews: false,
      );

      expect(isMoving(tester), isChosen);
    });
  }
}
