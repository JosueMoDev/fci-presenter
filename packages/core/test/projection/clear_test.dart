import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  const fragment = Fragment(id: 'line-1', text: 'Una línea');
  const content = ProjectableContent(
    origin: ContentOrigin(module: 'songs', id: 'song'),
    title: 'Canción',
    fragments: [fragment],
  );

  for (final mode in ProjectionMode.values) {
    test('CA-01 clearing leaves nothing live from $mode', () {
      final live = ProjectionState(
        liveContent: content,
        liveFragment: fragment,
        mode: mode,
      );

      expect(applyCommand(live, const Clear()), const ProjectionState());
    });
  }

  test('CA-06 nothing comes back after clearing', () {
    const commands = [
      Next(),
      Previous(),
      SetMode(ProjectionMode.textHidden),
      SetMode(ProjectionMode.normal),
    ];

    expect(
      commands.fold(const ProjectionState(), applyCommand),
      const ProjectionState(),
    );
  });
}
