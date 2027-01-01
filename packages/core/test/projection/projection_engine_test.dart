import 'dart:convert';

import 'package:core/core.dart';
import 'package:test/test.dart';

const _firstLine = Fragment(id: 'line-1', text: 'Primera frase\nSegunda frase');
const _secondLine = Fragment(id: 'line-2', text: 'Tercera frase');
const _thirdLine = Fragment(id: 'line-3', text: 'Cuarta frase');

const _song = ProjectableContent(
  origin: ContentOrigin(module: 'songs', id: 'song-1'),
  title: 'Canción de ejemplo',
  fragments: [_firstLine, _secondLine, _thirdLine],
);

const _verse = Fragment(
  id: 'verse-16',
  text: 'Texto de ejemplo del versículo',
  citation: 'Juan 3:16',
  attribution: 'RVR1960',
);

const _chapter = ProjectableContent(
  origin: ContentOrigin(module: 'bible', id: 'JHN.3'),
  title: 'Juan 3',
  fragments: [_verse],
);

ProjectionState _apply(
  List<ProjectionCommand> commands, {
  ProjectionState from = const ProjectionState(),
}) => commands.fold(from, applyCommand);

ProjectionState _songLiveAt(
  Fragment fragment, {
  ProjectionMode mode = ProjectionMode.normal,
}) => _apply([Project(content: _song, fragmentId: fragment.id), SetMode(mode)]);

void main() {
  test('starts with nothing live and in normal mode', () {
    const state = ProjectionState();

    expect(state.liveContent, isNull);
    expect(state.liveFragment, isNull);
    expect(state.mode, ProjectionMode.normal);
  });

  test('commands come from the operator by default', () {
    const commands = <ProjectionCommand>[
      Project(content: _song, fragmentId: 'line-1'),
      Next(),
      Previous(),
      SetMode(ProjectionMode.black),
    ];

    expect(
      commands.map((command) => command.origin),
      everyElement(CommandOrigin.operator),
    );
  });

  group('Project', () {
    test('CA-01 puts the given fragment live', () {
      final state = _apply([
        const Project(content: _song, fragmentId: 'line-2'),
      ]);

      expect(state.liveContent, _song);
      expect(state.liveFragment, _secondLine);
    });

    test('CA-01 replaces the previous fragment of the same content', () {
      final state = _apply([
        const Project(content: _song, fragmentId: 'line-3'),
        const Project(content: _song, fragmentId: 'line-1'),
      ]);

      expect(state.liveFragment, _firstLine);
    });

    test('CA-01 replaces the live content with another one', () {
      final state = _apply([
        const Project(content: _song, fragmentId: 'line-1'),
        const Project(content: _chapter, fragmentId: 'verse-16'),
      ]);

      expect(state.liveContent, _chapter);
      expect(state.liveFragment, _verse);
    });

    test('CA-01 keeps its own copy of the live content', () {
      final editableFragments = [_firstLine, _secondLine];
      final editableSong = ProjectableContent(
        origin: _song.origin,
        title: _song.title,
        fragments: editableFragments,
      );
      final live = _apply([
        Project(content: editableSong, fragmentId: 'line-1'),
      ]);

      editableFragments.clear();

      expect(live.liveFragment, _firstLine);
      expect(_apply([const Next()], from: live).liveFragment, _secondLine);
    });

    test('CA-02 ignores a fragment of another content', () {
      final before = _songLiveAt(_firstLine, mode: ProjectionMode.black);

      final after = _apply([
        const Project(content: _chapter, fragmentId: 'line-2'),
      ], from: before);

      expect(after, before);
    });

    test('CA-02 ignores an unknown fragment when nothing is live', () {
      final state = _apply([
        const Project(content: _song, fragmentId: 'unknown'),
      ]);

      expect(state, const ProjectionState());
    });
  });

  group('Next and Previous', () {
    test('CA-03 Next moves to the following fragment', () {
      final state = _apply([const Next()], from: _songLiveAt(_firstLine));

      expect(state.liveContent, _song);
      expect(state.liveFragment, _secondLine);
    });

    test('CA-03 Previous moves to the preceding fragment', () {
      final state = _apply([const Previous()], from: _songLiveAt(_thirdLine));

      expect(state.liveContent, _song);
      expect(state.liveFragment, _secondLine);
    });

    for (final mode in ProjectionMode.values) {
      test('CA-04 Next on the last fragment changes nothing in $mode', () {
        final before = _songLiveAt(_thirdLine, mode: mode);

        expect(_apply([const Next()], from: before), before);
      });

      test('CA-04 Previous on the first fragment changes nothing in $mode', () {
        final before = _songLiveAt(_firstLine, mode: mode);

        expect(_apply([const Previous()], from: before), before);
      });

      test('CA-04 both change nothing when nothing is live in $mode', () {
        final before = _apply([SetMode(mode)]);

        expect(_apply([const Next()], from: before), before);
        expect(_apply([const Previous()], from: before), before);
      });
    }
  });

  group('SetMode', () {
    for (final mode in ProjectionMode.values) {
      test('CA-05 changes to $mode and keeps the live fragment', () {
        final state = _apply([SetMode(mode)], from: _songLiveAt(_secondLine));

        expect(state.mode, mode);
        expect(state.liveContent, _song);
        expect(state.liveFragment, _secondLine);
      });

      test('CA-05 changes to $mode when nothing is live', () {
        final state = _apply([SetMode(mode)]);

        expect(state.mode, mode);
        expect(state.liveFragment, isNull);
      });
    }
  });

  group('Return to normal mode', () {
    const hiddenModes = [ProjectionMode.black, ProjectionMode.textHidden];
    const commands = <String, ProjectionCommand>{
      'Project': Project(content: _song, fragmentId: 'line-1'),
      'Project on the live fragment': Project(
        content: _song,
        fragmentId: 'line-2',
      ),
      'Next': Next(),
      'Previous': Previous(),
    };

    for (final mode in hiddenModes) {
      for (final MapEntry(key: name, value: command) in commands.entries) {
        test('CA-06 $name leaves $mode', () {
          final before = _songLiveAt(_secondLine, mode: mode);

          expect(before.mode, mode);
          expect(_apply([command], from: before).mode, ProjectionMode.normal);
        });
      }
    }
  });

  group('Serialization', () {
    final states = <String, ProjectionState>{
      'nothing live': const ProjectionState(),
      'nothing live in black': _apply([const SetMode(ProjectionMode.black)]),
      'a song line with hidden text': _songLiveAt(
        _secondLine,
        mode: ProjectionMode.textHidden,
      ),
      'a verse with citation and attribution': _apply([
        const Project(content: _chapter, fragmentId: 'verse-16'),
      ]),
    };

    for (final MapEntry(key: name, value: state) in states.entries) {
      test('CA-07 restores $name', () {
        final json = jsonDecode(jsonEncode(state.toJson()));

        expect(ProjectionState.fromJson(json as Map<String, Object?>), state);
      });
    }

    test('CA-07 keeps moving through the content after being restored', () {
      final json = jsonDecode(jsonEncode(_songLiveAt(_firstLine).toJson()));
      final restored = ProjectionState.fromJson(json as Map<String, Object?>);

      expect(_apply([const Next()], from: restored).liveFragment, _secondLine);
    });
  });
}
