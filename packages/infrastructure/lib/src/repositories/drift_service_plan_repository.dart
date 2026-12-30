import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftServicePlanRepository implements ServicePlanRepository {
  const new(this._database);

  final LibraryDatabase _database;

  @override
  Future<ServicePlan> load() => _database.transaction(() async {
    final items = [
      for (final row in await _items(isFinished: false)) await _itemFrom(row),
    ];
    final finishedItems = await _items(isFinished: true);
    final finishedAnnouncements = await _announcements(isFinished: true);
    return ServicePlan(
      items: items.nonNulls.toList(),
      canRecover: finishedItems.isNotEmpty || finishedAnnouncements.isNotEmpty,
    );
  });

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
            ),
        ]);
      });

  @override
  Future<void> finish() => _database.transaction(() async {
    final items = await _items(isFinished: false);
    final announcements = await _announcements(isFinished: false);
    if (items.isEmpty && announcements.isEmpty) return;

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
  });

  @override
  Future<void> recover() => _database.transaction(() async {
    final finished = await _items(isFinished: true);
    final current = await _items(isFinished: false);
    final hasWelcome = finished.any(_isWelcome);
    await _database.delete(_database.serviceItemRows).go();
    await _insert([
      for (final row in finished) _copyOf(row),
      for (final row in current)
        if (hasWelcome && _isWelcome(row))
          _copyOf(row)
              .copyWith(section: const Value(ServiceSection.announcements))
        else
          _copyOf(row),
    ]);
    await _database
        .update(_database.announcementRows)
        .write(const AnnouncementRowsCompanion(isFinished: Value(false)));
  });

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
      content.origin.module == BibleChapter.module ? content.title : null;

  bool _isWelcome(ServiceItemRow row) => row.section == ServiceSection.welcome;

  ServiceItemRowsCompanion _copyOf(ServiceItemRow row) =>
      ServiceItemRowsCompanion.insert(
        position: row.position,
        module: row.module,
        contentId: row.contentId,
        section: Value(row.section),
        title: Value(row.title),
      );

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
      default:
        return null;
    }
  }
}
