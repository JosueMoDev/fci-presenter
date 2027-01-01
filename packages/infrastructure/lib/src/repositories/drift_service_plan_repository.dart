import 'dart:convert';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftServicePlanRepository implements ServicePlanRepository {
  const new(this._database);

  final LibraryDatabase _database;

  @override
  Future<ServicePlan> load() => _database.transaction(() async {
    final items = await _contentsOf(await _items(isFinished: false));
    final finishedItems = await _items(isFinished: true);
    final finishedAnnouncements = await _announcements(isFinished: true);
    final finishedSermon = await _sermon(isFinished: true);
    final finishedVisitors = await _visitors(isFinished: true);
    return ServicePlan(
      items: items,
      welcome: await _text(LibraryDatabase.welcomeRowId) ?? defaultWelcome,
      sermon: await _sermon(isFinished: false) ?? const Sermon(),
      visitors: Visitors(
        message:
            await _text(LibraryDatabase.visitorsMessageRowId) ??
            Visitors.defaultMessage,
        names: await _visitors(isFinished: false),
        passesAlone:
            await _text(LibraryDatabase.visitorsPaceRowId) != _manualPace,
      ),
      canRecover:
          finishedItems.isNotEmpty ||
          finishedAnnouncements.isNotEmpty ||
          finishedSermon != null ||
          finishedVisitors.isNotEmpty,
    );
  });

  static const _automaticPace = 'automatic';
  static const _manualPace = 'manual';

  @override
  Future<List<ServiceItem>> finishedItems() => _database.transaction(
    () async => await _contentsOf(await _items(isFinished: true)),
  );

  @override
  Future<void> saveItems(List<ServiceItem> items) =>
      _database.transaction(() async {
        await _deleteItems(isFinished: false);
        await _insert([
          for (final item in items)
            ServiceItemRowsCompanion.insert(
              position: 0,
              module: item.content.origin.module,
              contentId: item.content.origin.id,
              section: Value(item.section),
              title: Value(_storedTitle(item.content)),
              fragments: Value(_storedFragments(item.content)),
              interval: Value(item.content.interval?.seconds),
            ),
        ]);
      });

  @override
  Future<void> saveWelcome(String text) =>
      _saveText(LibraryDatabase.welcomeRowId, text);

  @override
  Future<void> saveVisitors(Visitors visitors) =>
      _database.transaction(() async {
        await _saveText(LibraryDatabase.visitorsMessageRowId, visitors.message);
        await _saveText(
          LibraryDatabase.visitorsPaceRowId,
          visitors.passesAlone ? _automaticPace : _manualPace,
        );
        await _saveNames(visitors.names, isFinished: false);
      });

  @override
  Future<void> saveSermon(Sermon sermon) => sermon == const Sermon()
      ? _deleteSermon(isFinished: false)
      : _database
            .into(_database.sermonRows)
            .insertOnConflictUpdate(
              SermonRow(
                isFinished: false,
                topic: sermon.topic,
                preacher: sermon.preacher,
                title: sermon.title?.name,
                design: sermon.design.name,
                pointsMode: sermon.pointsMode.name,
                points: jsonEncode([
                  for (final point in sermon.points) point.toJson(),
                ]),
              ),
            );

  @override
  Future<void> finish() => _database.transaction(() async {
    final items = await _items(isFinished: false);
    final announcements = await _announcements(isFinished: false);
    final sermon = await _sermon(isFinished: false);
    final visitors = await _visitors(isFinished: false);
    if (items.isEmpty &&
        announcements.isEmpty &&
        (sermon?.isEmpty ?? true) &&
        visitors.isEmpty) {
      return;
    }

    await _deleteItems(isFinished: true);
    await (_database.delete(
      _database.announcementRows,
    )..where((table) => table.isFinished.equals(true))).go();
    await _database
        .update(_database.serviceItemRows)
        .write(const ServiceItemRowsCompanion(isFinished: Value(true)));
    await _database
        .update(_database.announcementRows)
        .write(const AnnouncementRowsCompanion(isFinished: Value(true)));
    await _saveNames(visitors, isFinished: true);
    await _saveNames(const [], isFinished: false);
    await _deleteSermon(isFinished: true);
    await _database
        .update(_database.sermonRows)
        .write(const SermonRowsCompanion(isFinished: Value(true)));
  });

  @override
  Future<void> recover() => _database.transaction(() async {
    final finished = await _items(isFinished: true);
    final current = await _items(isFinished: false);
    final hasReading = finished.any(_isReading);
    await _database.delete(_database.serviceItemRows).go();
    await _insert([
      for (final row in finished) _copyOf(row),
      for (final row in current)
        if (!hasReading || !_isReading(row)) _copyOf(row),
    ]);
    await _database
        .update(_database.announcementRows)
        .write(const AnnouncementRowsCompanion(isFinished: Value(false)));
    final names = Visitors(names: await _visitors(isFinished: true))
        .withNamesFrom((await _visitors(isFinished: false)).join('\n'))
        .names;
    await _saveNames(names, isFinished: false);
    await _saveNames(const [], isFinished: true);
    if (await _sermon(isFinished: true) == null) return;
    await _deleteSermon(isFinished: false);
    await _database
        .update(_database.sermonRows)
        .write(const SermonRowsCompanion(isFinished: Value(false)));
  });

  Future<String?> _text(int rowId) async {
    final row = await (_database.select(
      _database.sessionRows,
    )..where((table) => table.id.equals(rowId))).getSingleOrNull();
    return row?.data;
  }

  Future<void> _saveText(int rowId, String text) => _database
      .into(_database.sessionRows)
      .insertOnConflictUpdate(SessionRow(id: rowId, data: text));

  Future<List<String>> _visitors({required bool isFinished}) async {
    final row = await (_database.select(
      _database.visitorsRows,
    )..where((table) => table.isFinished.equals(isFinished))).getSingleOrNull();
    if (row == null) return const [];
    try {
      return switch (jsonDecode(row.names)) {
        final List<Object?> names => names.whereType<String>().toList(),
        _ => const [],
      };
    } on FormatException {
      return const [];
    }
  }

  Future<void> _saveNames(List<String> names, {required bool isFinished}) =>
      names.isEmpty
      ? (_database.delete(
          _database.visitorsRows,
        )..where((table) => table.isFinished.equals(isFinished))).go()
      : _database
            .into(_database.visitorsRows)
            .insertOnConflictUpdate(
              VisitorsRow(isFinished: isFinished, names: jsonEncode(names)),
            );

  Future<Sermon?> _sermon({required bool isFinished}) async {
    final row = await (_database.select(
      _database.sermonRows,
    )..where((table) => table.isFinished.equals(isFinished))).getSingleOrNull();
    return row == null
        ? null
        : Sermon(
            topic: row.topic,
            preacher: row.preacher,
            title: PreacherTitle.values.asNameMap()[row.title],
            design:
                CardDesign.values.asNameMap()[row.design] ?? CardDesign.classic,
            pointsMode:
                PointsMode.values.asNameMap()[row.pointsMode] ??
                PointsMode.adding,
            points: _pointsFrom(row.points),
          );
  }

  List<SermonPoint> _pointsFrom(String stored) {
    try {
      return SermonPoint.listFromJson(jsonDecode(stored));
    } on FormatException {
      return const [];
    }
  }

  Future<void> _deleteSermon({required bool isFinished}) => (_database.delete(
    _database.sermonRows,
  )..where((table) => table.isFinished.equals(isFinished))).go();

  Future<List<ServiceItemRow>> _items({required bool isFinished}) =>
      (_database.select(_database.serviceItemRows)
            ..where((table) => table.isFinished.equals(isFinished))
            ..orderBy([(table) => OrderingTerm(expression: table.position)]))
          .get();

  Future<List<AnnouncementRow>> _announcements({required bool isFinished}) =>
      (_database.select(
        _database.announcementRows,
      )..where((table) => table.isFinished.equals(isFinished))).get();

  Future<void> _deleteItems({required bool isFinished}) => (_database.delete(
    _database.serviceItemRows,
  )..where((table) => table.isFinished.equals(isFinished))).go();

  Future<void> _insert(List<ServiceItemRowsCompanion> items) => _database.batch(
    (batch) => batch.insertAll(_database.serviceItemRows, [
      for (final (position, item) in items.indexed)
        item.copyWith(position: Value(position)),
    ]),
  );

  String? _storedTitle(ProjectableContent content) =>
      switch (content.origin.module) {
        BibleChapter.module || ServiceFile.module => content.title,
        _ => null,
      };

  String? _storedFragments(ProjectableContent content) =>
      content.origin.module == ServiceFile.module
      ? jsonEncode(content.fragments.map(fragmentToJson).toList())
      : null;

  bool _isReading(ServiceItemRow row) => row.section == ServiceSection.reading;

  ServiceItemRowsCompanion _copyOf(ServiceItemRow row) =>
      ServiceItemRowsCompanion.insert(
        position: row.position,
        module: row.module,
        contentId: row.contentId,
        section: Value(row.section),
        title: Value(row.title),
        fragments: Value(row.fragments),
        interval: Value(row.interval),
      );

  Future<List<ServiceItem>> _contentsOf(List<ServiceItemRow> rows) async => [
    for (final row in rows) ?await _itemFrom(row),
  ];

  Future<ServiceItem?> _itemFrom(ServiceItemRow row) async {
    final content = await _contentOf(row);
    if (content == null) return null;
    return ServiceItem(
      section: row.section ?? ServiceSection.of(content.origin),
      content: content,
    );
  }

  Future<ProjectableContent?> _contentOf(ServiceItemRow item) async {
    switch (item.module) {
      case Song.module:
        final row = await (_database.select(
          _database.songRows,
        )..where((table) => table.id.equals(item.contentId))).getSingleOrNull();
        if (row == null) return null;
        return Song(
          id: row.id,
          title: row.title,
          lyrics: row.lyrics,
        ).toProjectable();
      case Announcement.module:
        final row = await (_database.select(
          _database.announcementRows,
        )..where((table) => table.id.equals(item.contentId))).getSingleOrNull();
        if (row == null) return null;
        return Announcement(
          id: row.id,
          title: row.title,
          text: row.body,
        ).toProjectable();
      case BibleChapter.module:
        final title = item.title;
        if (title == null) return null;
        return ProjectableContent(
          origin: ContentOrigin(module: item.module, id: item.contentId),
          title: title,
          fragments: const [],
        );
      case ServiceFile.module:
        return _fileFrom(item);
      default:
        return null;
    }
  }

  ProjectableContent? _fileFrom(ServiceItemRow item) {
    final title = item.title;
    final stored = item.fragments;
    if (title == null || stored == null) return null;
    return switch (jsonDecode(stored)) {
      final List<Object?> fragments => ProjectableContent(
        origin: ContentOrigin(module: item.module, id: item.contentId),
        title: title,
        fragments: fragments.map(fragmentFromJson).toList(),
        interval: SlideInterval.tryFromSeconds(item.interval),
      ),
      _ => null,
    };
  }
}
