import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:core/core.dart';
import 'package:display/electron.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/bootstrap/electron/electron_output.dart';
import 'package:presenter/bootstrap/electron/output_content.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/output/output_picture.dart';
import 'package:presenter/output/output_view.dart';
import 'package:presenter/output/picture_cache.dart';

const _line = Fragment(id: '1', text: 'Línea en vivo');
const _projection = ProjectionState(
  liveContent: ProjectableContent(
    origin: ContentOrigin(module: 'songs', id: 'uno'),
    title: 'Una',
    fragments: [_line],
  ),
  liveFragment: _line,
);

class _FakeShell implements Shell {
  final controller = StreamController<ShellMessage>.broadcast(sync: true);
  final sent = <String>[];

  @override
  Stream<ShellMessage> get messages => controller.stream;

  @override
  Future<Object?> request(String name, [Object? argument]) async => null;

  @override
  void send(String name, [Object? argument]) => sent.add(name);

  void show(OutputContent content) => controller.add((
    name: 'content',
    argument: jsonDecode(jsonEncode(content.toJson())),
  ));
}

void main() {
  late ui.Image page;

  setUpAll(() async => page = await createTestImage(width: 3));

  test('CA-07 el contenido llega completo a la salida', () {
    final content = OutputContent(
      projection: _projection,
      background: OutputBackgroundStyle.values.last,
      imageName: 'niño #1.jpg',
      fadesImage: true,
      theme: const ProjectionTheme(family: TextFamily.serif, hasShadow: true),
      textSize: OutputTextSize.oneHundredTwenty,
      imageShade: ImageShade.half,
      animation: OccasionAnimation.snow,
    );
    final received = OutputContent.fromJson(
      jsonDecode(jsonEncode(content.toJson())),
    );
    expect(received.projection, _projection);
    expect(received.background, content.background);
    expect(received.imageName, content.imageName);
    expect(received.fadesImage, isTrue);
    expect(received.theme, content.theme);
    expect(received.textSize, content.textSize);
    expect(received.imageShade, content.imageShade);
    expect(received.animation, OccasionAnimation.snow);
  });

  testWidgets('042 CA-14 la animación llega a la salida y se quita', (
    tester,
  ) async {
    final shell = _FakeShell();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ElectronOutput(shell: shell, loadImage: (_) async => null),
      ),
    );
    OccasionAnimation? shown() =>
        tester.widget<OutputView>(find.byType(OutputView)).animation;

    shell.show(
      const OutputContent(
        projection: _projection,
        animation: OccasionAnimation.snow,
      ),
    );
    await tester.pump();
    expect(shown(), OccasionAnimation.snow);

    shell.show(const OutputContent(projection: _projection));
    await tester.pump();
    expect(shown(), isNull);
  });

  testWidgets('CA-07 avisa que dibujó solo después de recibir lo suyo', (
    tester,
  ) async {
    final shell = _FakeShell();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: ElectronOutput(shell: shell, loadImage: (_) async => null),
        ),
      ),
    );
    await tester.pump();
    expect(shell.sent, ['ready']);
    expect(find.byType(OutputView), findsNothing);

    shell.show(const OutputContent(projection: _projection));
    await tester.pump();
    expect(shell.sent, ['ready', 'painted']);
    final view = tester.widget<OutputView>(find.byType(OutputView));
    expect(view.state, _projection);
  });

  testWidgets('CA-07 espera la imagen antes de mostrarse', (tester) async {
    final shell = _FakeShell();
    final image = Completer<Null>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: ElectronOutput(shell: shell, loadImage: (_) => image.future),
        ),
      ),
    );
    shell.show(
      const OutputContent(projection: _projection, imageName: 'a.jpg'),
    );
    await tester.pump();
    expect(shell.sent, ['ready']);
    image.complete();
    await tester.pump();
    await tester.pump();
    expect(shell.sent, ['ready', 'painted']);
  });

  testWidgets('033 CA-06 CA-11 the output opens with its page ready', (
    tester,
  ) async {
    final shell = _FakeShell();
    addTearDown(shell.controller.close);
    final gate = Completer<void>();
    final pictures = PictureCache(
      load: (_) async {
        await gate.future;
        return page.clone();
      },
    );
    addTearDown(pictures.dispose);
    await tester.pumpWidget(
      ElectronOutput(
        shell: shell,
        loadImage: (_) async => null,
        pictures: pictures,
      ),
    );
    final file = ServiceFile.pdf(
      id: 'a',
      name: 'Informe.pdf',
      file: 'servicio-1.pdf',
      pageCount: 2,
    );
    shell.show(
      OutputContent(
        projection: ProjectionState(
          liveContent: file,
          liveFragment: file.fragments.last,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(shell.sent, ['ready']);
    gate.complete();
    await tester.pumpAndSettle();
    expect(shell.sent, ['ready', 'painted']);
    expect(find.byType(OutputPicture), findsOneWidget);
  });
}
