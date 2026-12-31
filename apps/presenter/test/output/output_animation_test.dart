import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/output/animations/animation_style.dart';
import 'package:presenter/output/output_animation.dart';
import 'package:presenter/output/output_card.dart';
import 'package:presenter/output/output_clock.dart';
import 'package:presenter/output/output_picture.dart';
import 'package:presenter/output/output_text.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/picture_cache.dart';

ProjectionState _live(
  Fragment fragment, [
  ProjectionMode mode = ProjectionMode.normal,
]) => ProjectionState(
  liveContent: ProjectableContent(
    origin: const ContentOrigin(module: 'songs', id: 's'),
    title: 'Canto',
    fragments: [fragment],
  ),
  liveFragment: fragment,
  mode: mode,
);

const _line = Fragment(id: '1', text: 'Uno');
const _other = Fragment(id: '2', text: 'Dos');
const _card = Fragment(id: 'c', text: 'Tema', layout: FragmentLayout.lowerCard);
const _clock = Fragment(id: 't', text: '5:00', layout: FragmentLayout.clock);
const _photo = Fragment(
  id: 'f',
  text: '',
  picture: Picture(file: 'a.jpg'),
);
const _page = Fragment(
  id: 'p',
  text: '',
  picture: Picture(file: 'a.pdf', page: 1),
);
const _video = Fragment(id: 'v', text: '', video: 'a.mp4');

void main() {
  late ui.Image image;

  setUpAll(() async => image = await createTestImage(width: 4, height: 4));

  final layer = find.byType(OutputAnimation);

  Future<void> show(
    WidgetTester tester,
    ProjectionState state, {
    OccasionAnimation? animation = OccasionAnimation.hearts,
    bool isAnimated = true,
    PictureCache? pictures,
    Widget? video,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: OutputView(
          state: state,
          animation: animation,
          isAnimated: isAnimated,
          pictures: pictures,
          video: video,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('042 CA-02 CA-03 the words are in front of the animation', (
    tester,
  ) async {
    for (final (fragment, type) in [
      (_line, OutputText),
      (_card, OutputCard),
      (_clock, OutputClock),
    ]) {
      await show(tester, _live(fragment));

      final layers = tester.widget<Stack>(find.byType(Stack).first).children;
      final behind = layers.indexWhere((it) => it is OutputAnimation);
      final words = layers.indexWhere((it) => it.runtimeType == type);
      expect(behind, isPositive, reason: '$type');
      expect(words, greaterThan(behind), reason: '$type');
    }
  });

  testWidgets('042 CA-02 it is seen over a photo but not a PDF or a video', (
    tester,
  ) async {
    final pictures = PictureCache(load: (_) async => image.clone());
    addTearDown(pictures.dispose);
    final video = SizedBox(key: GlobalKey());

    await show(tester, _live(_photo), pictures: pictures);
    await tester.pump();
    expect(find.byType(OutputPicture), findsOneWidget);
    expect(layer, findsOneWidget);

    await show(tester, _live(_page), pictures: pictures);
    await tester.pump();
    expect(find.byType(OutputPicture), findsOneWidget);
    expect(layer, findsNothing);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);

    await show(tester, _live(_video), pictures: pictures, video: video);
    expect(layer, findsNothing);

    await show(tester, _live(_line), pictures: pictures);
    expect(layer, findsOneWidget);
  });

  testWidgets('042 CA-07 nothing on the screen restarts it', (tester) async {
    await show(tester, _live(_line));
    final before = tester.state(layer);

    for (final state in [
      _live(_other),
      _live(_card),
      _live(_line, ProjectionMode.textHidden),
      _live(_clock),
      const ProjectionState(),
    ]) {
      await show(tester, state);
      expect(tester.state(layer), same(before));
    }
  });

  testWidgets('042 CA-10 turning it on and off keeps the same video', (
    tester,
  ) async {
    const video = _Clip();
    await show(tester, _live(_video), animation: null, video: video);
    final before = tester.state(find.byType(_Clip));

    await show(tester, _live(_video), video: video);
    expect(tester.state(find.byType(_Clip)), same(before));
    await show(tester, _live(_video), animation: null, video: video);
    expect(tester.state(find.byType(_Clip)), same(before));
  });

  testWidgets('042 CA-01 the card does not enter again', (tester) async {
    await show(tester, _live(_card), animation: null);
    final before = tester.element(find.byType(OutputCard));

    await show(tester, _live(_card));

    expect(tester.element(find.byType(OutputCard)), same(before));
  });

  testWidgets('042 CA-11 turned off it uses nothing', (tester) async {
    await show(tester, _live(_line));
    expect(SchedulerBinding.instance.transientCallbackCount, isPositive);

    await show(tester, _live(_line), animation: null);

    expect(layer, findsNothing);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('042 CA-13 with reduced motion it stays still', (tester) async {
    await show(tester, _live(_line), isAnimated: false);

    expect(layer, findsOneWidget);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  test('042 CA-06 the eleven are drawn and none looks like another', () async {
    const size = Size(320, 180);
    final drawings = <String>{};
    for (final animation in OccasionAnimation.values) {
      final recorder = ui.PictureRecorder();
      animation.createScene().paint(Canvas(recorder), size, 30);
      final image = recorder.endRecording().toImageSync(320, 180);
      final bytes = await image.toByteData();
      final pixels = bytes?.buffer.asUint32List() ?? const <int>[];
      expect(pixels.where((it) => it != 0), isNotEmpty, reason: animation.name);
      drawings.add(pixels.join());
      image.dispose();
    }

    expect(drawings, hasLength(11));
    expect({
      for (final animation in OccasionAnimation.values)
        '${animation.label} ${animation.occasion}',
    }, hasLength(11));
  });

  test('042 CA-11 hours later it still draws the same amount', () {
    for (final animation in OccasionAnimation.values) {
      final scene = animation.createScene();
      int sizeAt(double seconds) {
        final recorder = ui.PictureRecorder();
        scene.paint(Canvas(recorder), const Size(1920, 1080), seconds);
        final picture = recorder.endRecording();
        final size = picture.approximateBytesUsed;
        picture.dispose();
        return size;
      }

      expect(
        sizeAt(4 * 3600.0),
        lessThan(sizeAt(30) * 3),
        reason: animation.name,
      );
    }
  });
}

class _Clip extends StatefulWidget {
  const new();

  @override
  State<_Clip> createState() => _ClipState();
}

class _ClipState extends State<_Clip> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
