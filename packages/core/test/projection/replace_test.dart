import 'package:core/core.dart';
import 'package:test/test.dart';

ProjectableContent _content(String version) => ProjectableContent(
  origin: ContentOrigin(module: 'bible', id: '$version/GEN.1'),
  title: version,
  fragments: [
    for (final id in ['verse-1', 'verse-2'])
      Fragment(id: id, text: '$version $id'),
  ],
);

void main() {
  for (final mode in ProjectionMode.values) {
    test('CA-06 replacing what is live keeps the mode $mode', () {
      final live = applyCommand(
        applyCommand(
          const ProjectionState(),
          Project(content: _content('A'), fragmentId: 'verse-2'),
        ),
        SetMode(mode),
      );

      final replaced = applyCommand(
        live,
        Replace(content: _content('B'), fragmentId: 'verse-2'),
      );

      expect(replaced.liveFragment?.text, 'B verse-2');
      expect(replaced.mode, mode);
      expect(
        applyCommand(
          live,
          Replace(content: _content('B'), fragmentId: 'verse-9'),
        ),
        live,
      );
    });
  }
}
