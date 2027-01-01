import 'package:core/core.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/bootstrap/presenter_app.dart';
import 'package:presenter/features/announcements/announcement_providers.dart';
import 'package:presenter/features/clock/alarm.dart';
import 'package:presenter/features/clock/service_clock_notifier.dart';
import 'package:presenter/features/projection/close_guard.dart';
import 'package:presenter/features/projection/outputs_notifier.dart';
import 'package:presenter/features/projection/projection_notifier.dart';
import 'package:presenter/features/projection/projection_screen.dart';
import 'package:presenter/features/projection/session_keeper.dart';
import 'package:presenter/features/service_plan/service_plan_notifier.dart';
import 'package:presenter/features/songs/song_import_providers.dart';
import 'package:presenter/features/songs/song_providers.dart';
import 'package:presenter/features/startup/startup_screen.dart';

import 'fake_assets.dart';
import 'fake_bible.dart';
import 'fake_display_gateway.dart';
import 'fake_repositories.dart';

const welcomeText = 'Bienvenidos a Fraternidad Cristiana';

const praise = Song(
  id: 'praise',
  title: 'Grande es tu amor',
  artists: ['José Peña'],
  lyrics: 'Uno\n\nDos',
);
const faithful = Song(
  id: 'faithful',
  title: 'Tu fidelidad',
  artists: ['Coro'],
  lyrics: 'Primera frase\nCada día veo tu amor\n\nOtra línea',
);
const forever = Song(
  id: 'forever',
  title: 'Cantaré por siempre',
  lyrics: 'Solo una',
);

final ProjectableContent sampleFile = ServiceFile.pdf(
  id: 'sample',
  name: 'Informe.pdf',
  file: 'servicio-informe.pdf',
  pageCount: 2,
);

class StoredService implements ServicePlanRepository {
  new([this.plan = const ServicePlan()]);

  ServicePlan plan;
  ServicePlan? _finished;
  bool fails = false;

  @override
  Future<ServicePlan> load() async {
    _failIfNeeded();
    return plan.copyWith(canRecover: _finished != null);
  }

  @override
  Future<List<ServiceItem>> finishedItems() async =>
      _finished?.items ?? const [];

  @override
  Future<void> saveItems(List<ServiceItem> items) async {
    _failIfNeeded();
    plan = plan.copyWith(items: items);
  }

  @override
  Future<void> saveWelcome(String text) async {
    _failIfNeeded();
    plan = plan.copyWith(welcome: text);
  }

  @override
  Future<void> saveSermon(Sermon sermon) async {
    _failIfNeeded();
    plan = plan.copyWith(sermon: sermon);
  }

  @override
  Future<void> saveVisitors(Visitors visitors) async {
    _failIfNeeded();
    plan = plan.copyWith(visitors: visitors);
  }

  @override
  Future<void> finish() async {
    _failIfNeeded();
    _finished = plan;
    plan = ServicePlan(
      welcome: plan.welcome,
      visitors: plan.visitors.copyWith(names: const []),
    );
  }

  @override
  Future<void> recover() async {
    _failIfNeeded();
    plan = (_finished ?? plan).copyWith(welcome: plan.welcome);
    _finished = null;
  }

  void _failIfNeeded() {
    if (fails) throw Exception('disk');
  }
}

class StoredSession implements SessionStore {
  Session? session;

  @override
  Future<Session?> load() async => session;

  @override
  Future<void> save(Session session) async => this.session = session;
}

class ServiceApp {
  new({
    ServicePlan plan = const ServicePlan(),
    List<Song> songs = const [praise, faithful, forever],
    List<Announcement> announcements = const [],
    FakeAssets? assets,
    this.time,
    this.alarm,
    FakeBible? bible,
  }) : bible = bible ?? FakeBible(settings: FakeBible.ready),
       assets = assets ?? FakeAssets(),
       service = StoredService(plan),
       songs = FakeSongRepository(songs),
       announcements = FakeAnnouncementRepository(announcements);

  final DateTime Function()? time;
  final Alarm? alarm;
  final StoredService service;
  final FakeSongRepository songs;
  List<XFile> songFiles = [];
  final FakeAnnouncementRepository announcements;
  final FakeAssets assets;
  final session = StoredSession();
  final FakeBible bible;

  late FakeDisplayGateway gateway;
  late ProviderContainer container;
  late CloseGuard guard;

  ProjectionState get live => container.read(projectionProvider);

  String? get liveText => live.liveFragment?.text;

  Future<void> open(
    WidgetTester tester, {
    Size window = const Size(1440, 900),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = window;
    addTearDown(tester.view.reset);
    gateway = FakeDisplayGateway();
    container = ProviderContainer(
      overrides: [
        ...bible.overrides,
        ...assets.overrides,
        if (time case final time?) clockTimeProvider.overrideWithValue(time),
        alarmProvider.overrideWithValue(alarm),
        displayGatewayProvider.overrideWithValue(gateway),
        sessionStoreProvider.overrideWithValue(session),
        servicePlanRepositoryProvider.overrideWithValue(service),
        songRepositoryProvider.overrideWithValue(songs),
        pickSongFileProvider.overrideWithValue(() async => songFiles),
        readSongImportProvider.overrideWithValue(
          (bytes, library) async => SongImport.tryRead(bytes, library: library),
        ),
        announcementRepositoryProvider.overrideWithValue(announcements),
        clockProvider.overrideWithValue(() => DateTime(2027, 1, 3, 9)),
      ],
    );
    addTearDown(container.dispose);
    guard = CloseGuard(container);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: PresenterApp(
          navigatorKey: guard.navigatorKey,
          home: const StartupScreen(child: ProjectionScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

ProjectableContent passageOfJohn(String verses) => ProjectableContent(
  origin: ContentOrigin(module: BibleChapter.module, id: '7/JHN.3.$verses'),
  title: 'Juan 3:$verses · ABC',
  fragments: const [],
);

Finder keyed(String key) => find.byKey(ValueKey(key));

Finder stepCircle(ServiceStep step) => keyed('service-step-${step.name}');

Finder planRow(ServiceSection section, int index) =>
    keyed('plan-${section.name}-$index');

Finder inside(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openStep(WidgetTester tester, ServiceStep step) =>
    tapAndSettle(tester, stepCircle(step));

Future<void> write(WidgetTester tester, String key, String text) async {
  await tester.enterText(keyed(key), text);
  await tester.pumpAndSettle();
}

Future<void> projectRow(WidgetTester tester, Finder row) =>
    tapAndSettle(tester, inside(row, find.byTooltip('Proyectar')));

Future<void> removeRow(WidgetTester tester, Finder row) =>
    tapAndSettle(tester, inside(row, find.byTooltip('Quitar del servicio')));
