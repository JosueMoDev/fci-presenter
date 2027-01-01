import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presenter/design_system/output_backgrounds.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/themes/output_background_notifier.dart';

import '../../support/fake_bible.dart';
import '../../support/operator_panel.dart';

class _MemorySessionStore implements SessionStore {
  Session? session;
  bool fails = false;

  @override
  Future<Session?> load() async {
    if (fails) throw const FormatException('damaged');
    return session;
  }

  @override
  Future<void> save(Session session) async {
    if (fails) throw Exception('disk');
    this.session = session;
  }
}

void main() {
  late _MemorySessionStore store;

  setUp(() => store = _MemorySessionStore());

  Future<ProviderContainer> openApp() async {
    final container = ProviderContainer(
      overrides: [sessionStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    await keepSession(container);
    return container;
  }

  test('what was live and the background come back', () async {
    final before = await openApp();
    before
        .read(projectionProvider.notifier)
        .project(longSong, longSong.fragments[3]);
    before
        .read(outputBackgroundProvider.notifier)
        .select(OutputBackgroundStyle.sunset);
    await pumpEventQueue();

    final after = await openApp();

    expect(after.read(projectionProvider).liveFragment, longSong.fragments[3]);
    expect(after.read(outputBackgroundProvider), OutputBackgroundStyle.sunset);
  });

  test('CA-08 what was cleared does not come back', () async {
    final before = await openApp();
    before.read(projectionProvider.notifier)
      ..project(longSong, longSong.fragments[3])
      ..clear();
    await pumpEventQueue();

    final after = await openApp();

    expect(after.read(projectionProvider), const ProjectionState());
  });

  test('a live verse comes back', () async {
    final chapter = FakeBible.chapterOf(
      FakeBible.version,
      FakeBible.john,
      3,
    ).toProjectable();
    final container = await openApp();

    container
        .read(projectionProvider.notifier)
        .project(chapter, chapter.fragments.first);
    await pumpEventQueue();

    final after = await openApp();

    expect(
      after.read(projectionProvider).liveFragment,
      chapter.fragments.first,
    );
  });

  test('a damaged session or a full disk never stops projecting', () async {
    store.fails = true;
    final container = await openApp();

    container
        .read(projectionProvider.notifier)
        .project(longSong, longSong.fragments.first);
    await pumpEventQueue();

    expect(
      container.read(projectionProvider).liveFragment,
      longSong.fragments.first,
    );
  });
}
