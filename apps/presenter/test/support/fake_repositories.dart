import 'dart:async';

import 'package:core/core.dart';

class FakeSongRepository implements SongRepository {
  new([List<Song> songs = const []])
    : _songs = {for (final song in songs) song.id: song};

  final Map<String, Song> _songs;
  final _changes = StreamController<void>.broadcast();
  bool failsToSave = false;

  @override
  Stream<List<SongMatch>> search(String query) async* {
    yield _matches(query);
    yield* _changes.stream.map((_) => _matches(query));
  }

  @override
  Future<Song?> find(String id) async => _songs[id];

  @override
  Future<List<Song>> all() async => _songs.values.toList();

  @override
  Future<void> addAll(List<Song> songs) async {
    if (failsToSave) throw Exception('disk');
    for (final song in songs) {
      _songs.putIfAbsent(song.id, () => song);
    }
    _changes.add(null);
  }

  @override
  Future<void> save(Song song) async {
    if (failsToSave) throw Exception('disk');
    _songs[song.id] = song;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    if (failsToSave) throw Exception('disk');
    _songs.remove(id);
    _changes.add(null);
  }

  Map<String, SongBackground> savedBackgrounds = {};

  @override
  Future<Map<String, SongBackground>> backgrounds() async => savedBackgrounds;

  @override
  Future<void> saveBackgrounds(Map<String, SongBackground?> backgrounds) async {
    if (failsToSave) throw Exception('disk');
    savedBackgrounds = {
      for (final MapEntry(key: id, value: kept) in savedBackgrounds.entries)
        if (!backgrounds.containsKey(id)) id: kept,
      for (final MapEntry(key: id, value: background) in backgrounds.entries)
        id: ?background,
    };
  }

  List<SongMatch> _matches(String query) => [
    for (final song in _songs.values)
      if (matchesWords(
        '${song.title} ${song.artists.join(' ')} ${song.lyrics}',
        searchWords(query),
      ))
        SongMatch.of(song, query),
  ];
}

class FakeAnnouncementRepository implements AnnouncementRepository {
  new([List<Announcement> announcements = const []])
    : _announcements = {for (final item in announcements) item.id: item};

  final Map<String, Announcement> _announcements;
  final _changes = StreamController<void>.broadcast();

  List<Announcement> get all => _announcements.values.toList();

  @override
  Stream<List<Announcement>> watchAll() async* {
    yield all;
    yield* _changes.stream.map((_) => all);
  }

  @override
  Future<Announcement?> find(String id) async => _announcements[id];

  @override
  Future<void> save(Announcement announcement) async {
    _announcements[announcement.id] = announcement;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _announcements.remove(id);
    _changes.add(null);
  }
}

class FakeServicePlanRepository implements ServicePlanRepository {
  new([this.plan = const ServicePlan()]);

  ServicePlan plan;
  List<ServiceItem> saved = [];
  int finishedTimes = 0;
  bool fails = false;

  @override
  Future<ServicePlan> load() async => plan;

  @override
  Future<List<ServiceItem>> finishedItems() async => const [];

  @override
  Future<void> saveItems(List<ServiceItem> items) async {
    if (fails) throw Exception('disk');
    saved = items;
  }

  @override
  Future<void> saveWelcome(String text) async {
    if (fails) throw Exception('disk');
  }

  @override
  Future<void> saveSermon(Sermon sermon) async {
    if (fails) throw Exception('disk');
  }

  @override
  Future<void> saveVisitors(Visitors visitors) async {
    if (fails) throw Exception('disk');
  }

  @override
  Future<void> finish() async {
    finishedTimes++;
    plan = const ServicePlan(canRecover: true);
  }

  @override
  Future<void> recover() async => plan = const ServicePlan();
}
