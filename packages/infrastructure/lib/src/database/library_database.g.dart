// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_database.dart';

// ignore_for_file: type=lint
class $SongRowsTable extends SongRows with TableInfo<$SongRowsTable, SongRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lyricsMeta = const VerificationMeta('lyrics');
  @override
  late final GeneratedColumn<String> lyrics = GeneratedColumn<String>(
    'lyrics',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, lyrics];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'song_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('lyrics')) {
      context.handle(
        _lyricsMeta,
        lyrics.isAcceptableOrUnknown(data['lyrics']!, _lyricsMeta),
      );
    } else if (isInserting) {
      context.missing(_lyricsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SongRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      lyrics: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lyrics'],
      )!,
    );
  }

  @override
  $SongRowsTable createAlias(String alias) {
    return $SongRowsTable(attachedDatabase, alias);
  }
}

class SongRow extends DataClass implements Insertable<SongRow> {
  final String id;
  final String title;
  final String lyrics;
  const SongRow({required this.id, required this.title, required this.lyrics});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['lyrics'] = Variable<String>(lyrics);
    return map;
  }

  SongRowsCompanion toCompanion(bool nullToAbsent) {
    return SongRowsCompanion(
      id: Value(id),
      title: Value(title),
      lyrics: Value(lyrics),
    );
  }

  factory SongRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      lyrics: serializer.fromJson<String>(json['lyrics']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'lyrics': serializer.toJson<String>(lyrics),
    };
  }

  SongRow copyWith({String? id, String? title, String? lyrics}) => SongRow(
    id: id ?? this.id,
    title: title ?? this.title,
    lyrics: lyrics ?? this.lyrics,
  );
  SongRow copyWithCompanion(SongRowsCompanion data) {
    return SongRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      lyrics: data.lyrics.present ? data.lyrics.value : this.lyrics,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('lyrics: $lyrics')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, lyrics);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.lyrics == this.lyrics);
}

class SongRowsCompanion extends UpdateCompanion<SongRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> lyrics;
  final Value<int> rowid;
  const SongRowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.lyrics = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongRowsCompanion.insert({
    required String id,
    required String title,
    required String lyrics,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       lyrics = Value(lyrics);
  static Insertable<SongRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? lyrics,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (lyrics != null) 'lyrics': lyrics,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? lyrics,
    Value<int>? rowid,
  }) {
    return SongRowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      lyrics: lyrics ?? this.lyrics,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (lyrics.present) {
      map['lyrics'] = Variable<String>(lyrics.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongRowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('lyrics: $lyrics, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongLabelRowsTable extends SongLabelRows
    with TableInfo<$SongLabelRowsTable, SongLabelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongLabelRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES song_rows (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SongLabelKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SongLabelKind>($SongLabelRowsTable.$converterkind);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [songId, kind, position, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'song_label_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongLabelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {songId, kind, position};
  @override
  SongLabelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongLabelRow(
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      kind: $SongLabelRowsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SongLabelRowsTable createAlias(String alias) {
    return $SongLabelRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SongLabelKind, String, String> $converterkind =
      const EnumNameConverter<SongLabelKind>(SongLabelKind.values);
}

class SongLabelRow extends DataClass implements Insertable<SongLabelRow> {
  final String songId;
  final SongLabelKind kind;
  final int position;
  final String name;
  const SongLabelRow({
    required this.songId,
    required this.kind,
    required this.position,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['song_id'] = Variable<String>(songId);
    {
      map['kind'] = Variable<String>(
        $SongLabelRowsTable.$converterkind.toSql(kind),
      );
    }
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    return map;
  }

  SongLabelRowsCompanion toCompanion(bool nullToAbsent) {
    return SongLabelRowsCompanion(
      songId: Value(songId),
      kind: Value(kind),
      position: Value(position),
      name: Value(name),
    );
  }

  factory SongLabelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongLabelRow(
      songId: serializer.fromJson<String>(json['songId']),
      kind: $SongLabelRowsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'songId': serializer.toJson<String>(songId),
      'kind': serializer.toJson<String>(
        $SongLabelRowsTable.$converterkind.toJson(kind),
      ),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
    };
  }

  SongLabelRow copyWith({
    String? songId,
    SongLabelKind? kind,
    int? position,
    String? name,
  }) => SongLabelRow(
    songId: songId ?? this.songId,
    kind: kind ?? this.kind,
    position: position ?? this.position,
    name: name ?? this.name,
  );
  SongLabelRow copyWithCompanion(SongLabelRowsCompanion data) {
    return SongLabelRow(
      songId: data.songId.present ? data.songId.value : this.songId,
      kind: data.kind.present ? data.kind.value : this.kind,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongLabelRow(')
          ..write('songId: $songId, ')
          ..write('kind: $kind, ')
          ..write('position: $position, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(songId, kind, position, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongLabelRow &&
          other.songId == this.songId &&
          other.kind == this.kind &&
          other.position == this.position &&
          other.name == this.name);
}

class SongLabelRowsCompanion extends UpdateCompanion<SongLabelRow> {
  final Value<String> songId;
  final Value<SongLabelKind> kind;
  final Value<int> position;
  final Value<String> name;
  final Value<int> rowid;
  const SongLabelRowsCompanion({
    this.songId = const Value.absent(),
    this.kind = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongLabelRowsCompanion.insert({
    required String songId,
    required SongLabelKind kind,
    required int position,
    required String name,
    this.rowid = const Value.absent(),
  }) : songId = Value(songId),
       kind = Value(kind),
       position = Value(position),
       name = Value(name);
  static Insertable<SongLabelRow> custom({
    Expression<String>? songId,
    Expression<String>? kind,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (songId != null) 'song_id': songId,
      if (kind != null) 'kind': kind,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongLabelRowsCompanion copyWith({
    Value<String>? songId,
    Value<SongLabelKind>? kind,
    Value<int>? position,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return SongLabelRowsCompanion(
      songId: songId ?? this.songId,
      kind: kind ?? this.kind,
      position: position ?? this.position,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $SongLabelRowsTable.$converterkind.toSql(kind.value),
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongLabelRowsCompanion(')
          ..write('songId: $songId, ')
          ..write('kind: $kind, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnouncementRowsTable extends AnnouncementRows
    with TableInfo<$AnnouncementRowsTable, AnnouncementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnouncementRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresOnMeta = const VerificationMeta(
    'expiresOn',
  );
  @override
  late final GeneratedColumn<String> expiresOn = GeneratedColumn<String>(
    'expires_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFinishedMeta = const VerificationMeta(
    'isFinished',
  );
  @override
  late final GeneratedColumn<bool> isFinished = GeneratedColumn<bool>(
    'is_finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notice'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    expiresOn,
    isFinished,
    kind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'announcement_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnnouncementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
    }
    if (data.containsKey('is_finished')) {
      context.handle(
        _isFinishedMeta,
        isFinished.isAcceptableOrUnknown(data['is_finished']!, _isFinishedMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnnouncementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnnouncementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_on'],
      ),
      isFinished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_finished'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $AnnouncementRowsTable createAlias(String alias) {
    return $AnnouncementRowsTable(attachedDatabase, alias);
  }
}

class AnnouncementRow extends DataClass implements Insertable<AnnouncementRow> {
  final String id;
  final String title;
  final String body;
  final String? expiresOn;
  final bool isFinished;
  final String kind;
  const AnnouncementRow({
    required this.id,
    required this.title,
    required this.body,
    this.expiresOn,
    required this.isFinished,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<String>(expiresOn);
    }
    map['is_finished'] = Variable<bool>(isFinished);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  AnnouncementRowsCompanion toCompanion(bool nullToAbsent) {
    return AnnouncementRowsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      isFinished: Value(isFinished),
      kind: Value(kind),
    );
  }

  factory AnnouncementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnnouncementRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      expiresOn: serializer.fromJson<String?>(json['expiresOn']),
      isFinished: serializer.fromJson<bool>(json['isFinished']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'expiresOn': serializer.toJson<String?>(expiresOn),
      'isFinished': serializer.toJson<bool>(isFinished),
      'kind': serializer.toJson<String>(kind),
    };
  }

  AnnouncementRow copyWith({
    String? id,
    String? title,
    String? body,
    Value<String?> expiresOn = const Value.absent(),
    bool? isFinished,
    String? kind,
  }) => AnnouncementRow(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    isFinished: isFinished ?? this.isFinished,
    kind: kind ?? this.kind,
  );
  AnnouncementRow copyWithCompanion(AnnouncementRowsCompanion data) {
    return AnnouncementRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      isFinished: data.isFinished.present
          ? data.isFinished.value
          : this.isFinished,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('isFinished: $isFinished, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, body, expiresOn, isFinished, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnnouncementRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.expiresOn == this.expiresOn &&
          other.isFinished == this.isFinished &&
          other.kind == this.kind);
}

class AnnouncementRowsCompanion extends UpdateCompanion<AnnouncementRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> expiresOn;
  final Value<bool> isFinished;
  final Value<String> kind;
  final Value<int> rowid;
  const AnnouncementRowsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.isFinished = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnouncementRowsCompanion.insert({
    required String id,
    required String title,
    required String body,
    this.expiresOn = const Value.absent(),
    this.isFinished = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body);
  static Insertable<AnnouncementRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? expiresOn,
    Expression<bool>? isFinished,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (isFinished != null) 'is_finished': isFinished,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnouncementRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? expiresOn,
    Value<bool>? isFinished,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return AnnouncementRowsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      expiresOn: expiresOn ?? this.expiresOn,
      isFinished: isFinished ?? this.isFinished,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<String>(expiresOn.value);
    }
    if (isFinished.present) {
      map['is_finished'] = Variable<bool>(isFinished.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnouncementRowsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('isFinished: $isFinished, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SermonRowsTable extends SermonRows
    with TableInfo<$SermonRowsTable, SermonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SermonRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isFinishedMeta = const VerificationMeta(
    'isFinished',
  );
  @override
  late final GeneratedColumn<bool> isFinished = GeneratedColumn<bool>(
    'is_finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_finished" IN (0, 1))',
    ),
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preacherMeta = const VerificationMeta(
    'preacher',
  );
  @override
  late final GeneratedColumn<String> preacher = GeneratedColumn<String>(
    'preacher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<String> points = GeneratedColumn<String>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _designMeta = const VerificationMeta('design');
  @override
  late final GeneratedColumn<String> design = GeneratedColumn<String>(
    'design',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('classic'),
  );
  static const VerificationMeta _pointsModeMeta = const VerificationMeta(
    'pointsMode',
  );
  @override
  late final GeneratedColumn<String> pointsMode = GeneratedColumn<String>(
    'points_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('adding'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    isFinished,
    topic,
    preacher,
    points,
    title,
    design,
    pointsMode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sermon_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SermonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_finished')) {
      context.handle(
        _isFinishedMeta,
        isFinished.isAcceptableOrUnknown(data['is_finished']!, _isFinishedMeta),
      );
    } else if (isInserting) {
      context.missing(_isFinishedMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('preacher')) {
      context.handle(
        _preacherMeta,
        preacher.isAcceptableOrUnknown(data['preacher']!, _preacherMeta),
      );
    } else if (isInserting) {
      context.missing(_preacherMeta);
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('design')) {
      context.handle(
        _designMeta,
        design.isAcceptableOrUnknown(data['design']!, _designMeta),
      );
    }
    if (data.containsKey('points_mode')) {
      context.handle(
        _pointsModeMeta,
        pointsMode.isAcceptableOrUnknown(data['points_mode']!, _pointsModeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isFinished};
  @override
  SermonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SermonRow(
      isFinished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_finished'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      preacher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preacher'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}points'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      design: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}design'],
      )!,
      pointsMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}points_mode'],
      )!,
    );
  }

  @override
  $SermonRowsTable createAlias(String alias) {
    return $SermonRowsTable(attachedDatabase, alias);
  }
}

class SermonRow extends DataClass implements Insertable<SermonRow> {
  final bool isFinished;
  final String topic;
  final String preacher;
  final String points;
  final String? title;
  final String design;
  final String pointsMode;
  const SermonRow({
    required this.isFinished,
    required this.topic,
    required this.preacher,
    required this.points,
    this.title,
    required this.design,
    required this.pointsMode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_finished'] = Variable<bool>(isFinished);
    map['topic'] = Variable<String>(topic);
    map['preacher'] = Variable<String>(preacher);
    map['points'] = Variable<String>(points);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['design'] = Variable<String>(design);
    map['points_mode'] = Variable<String>(pointsMode);
    return map;
  }

  SermonRowsCompanion toCompanion(bool nullToAbsent) {
    return SermonRowsCompanion(
      isFinished: Value(isFinished),
      topic: Value(topic),
      preacher: Value(preacher),
      points: Value(points),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      design: Value(design),
      pointsMode: Value(pointsMode),
    );
  }

  factory SermonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SermonRow(
      isFinished: serializer.fromJson<bool>(json['isFinished']),
      topic: serializer.fromJson<String>(json['topic']),
      preacher: serializer.fromJson<String>(json['preacher']),
      points: serializer.fromJson<String>(json['points']),
      title: serializer.fromJson<String?>(json['title']),
      design: serializer.fromJson<String>(json['design']),
      pointsMode: serializer.fromJson<String>(json['pointsMode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isFinished': serializer.toJson<bool>(isFinished),
      'topic': serializer.toJson<String>(topic),
      'preacher': serializer.toJson<String>(preacher),
      'points': serializer.toJson<String>(points),
      'title': serializer.toJson<String?>(title),
      'design': serializer.toJson<String>(design),
      'pointsMode': serializer.toJson<String>(pointsMode),
    };
  }

  SermonRow copyWith({
    bool? isFinished,
    String? topic,
    String? preacher,
    String? points,
    Value<String?> title = const Value.absent(),
    String? design,
    String? pointsMode,
  }) => SermonRow(
    isFinished: isFinished ?? this.isFinished,
    topic: topic ?? this.topic,
    preacher: preacher ?? this.preacher,
    points: points ?? this.points,
    title: title.present ? title.value : this.title,
    design: design ?? this.design,
    pointsMode: pointsMode ?? this.pointsMode,
  );
  SermonRow copyWithCompanion(SermonRowsCompanion data) {
    return SermonRow(
      isFinished: data.isFinished.present
          ? data.isFinished.value
          : this.isFinished,
      topic: data.topic.present ? data.topic.value : this.topic,
      preacher: data.preacher.present ? data.preacher.value : this.preacher,
      points: data.points.present ? data.points.value : this.points,
      title: data.title.present ? data.title.value : this.title,
      design: data.design.present ? data.design.value : this.design,
      pointsMode: data.pointsMode.present
          ? data.pointsMode.value
          : this.pointsMode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SermonRow(')
          ..write('isFinished: $isFinished, ')
          ..write('topic: $topic, ')
          ..write('preacher: $preacher, ')
          ..write('points: $points, ')
          ..write('title: $title, ')
          ..write('design: $design, ')
          ..write('pointsMode: $pointsMode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isFinished,
    topic,
    preacher,
    points,
    title,
    design,
    pointsMode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SermonRow &&
          other.isFinished == this.isFinished &&
          other.topic == this.topic &&
          other.preacher == this.preacher &&
          other.points == this.points &&
          other.title == this.title &&
          other.design == this.design &&
          other.pointsMode == this.pointsMode);
}

class SermonRowsCompanion extends UpdateCompanion<SermonRow> {
  final Value<bool> isFinished;
  final Value<String> topic;
  final Value<String> preacher;
  final Value<String> points;
  final Value<String?> title;
  final Value<String> design;
  final Value<String> pointsMode;
  final Value<int> rowid;
  const SermonRowsCompanion({
    this.isFinished = const Value.absent(),
    this.topic = const Value.absent(),
    this.preacher = const Value.absent(),
    this.points = const Value.absent(),
    this.title = const Value.absent(),
    this.design = const Value.absent(),
    this.pointsMode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SermonRowsCompanion.insert({
    required bool isFinished,
    required String topic,
    required String preacher,
    this.points = const Value.absent(),
    this.title = const Value.absent(),
    this.design = const Value.absent(),
    this.pointsMode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : isFinished = Value(isFinished),
       topic = Value(topic),
       preacher = Value(preacher);
  static Insertable<SermonRow> custom({
    Expression<bool>? isFinished,
    Expression<String>? topic,
    Expression<String>? preacher,
    Expression<String>? points,
    Expression<String>? title,
    Expression<String>? design,
    Expression<String>? pointsMode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isFinished != null) 'is_finished': isFinished,
      if (topic != null) 'topic': topic,
      if (preacher != null) 'preacher': preacher,
      if (points != null) 'points': points,
      if (title != null) 'title': title,
      if (design != null) 'design': design,
      if (pointsMode != null) 'points_mode': pointsMode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SermonRowsCompanion copyWith({
    Value<bool>? isFinished,
    Value<String>? topic,
    Value<String>? preacher,
    Value<String>? points,
    Value<String?>? title,
    Value<String>? design,
    Value<String>? pointsMode,
    Value<int>? rowid,
  }) {
    return SermonRowsCompanion(
      isFinished: isFinished ?? this.isFinished,
      topic: topic ?? this.topic,
      preacher: preacher ?? this.preacher,
      points: points ?? this.points,
      title: title ?? this.title,
      design: design ?? this.design,
      pointsMode: pointsMode ?? this.pointsMode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isFinished.present) {
      map['is_finished'] = Variable<bool>(isFinished.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (preacher.present) {
      map['preacher'] = Variable<String>(preacher.value);
    }
    if (points.present) {
      map['points'] = Variable<String>(points.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (design.present) {
      map['design'] = Variable<String>(design.value);
    }
    if (pointsMode.present) {
      map['points_mode'] = Variable<String>(pointsMode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SermonRowsCompanion(')
          ..write('isFinished: $isFinished, ')
          ..write('topic: $topic, ')
          ..write('preacher: $preacher, ')
          ..write('points: $points, ')
          ..write('title: $title, ')
          ..write('design: $design, ')
          ..write('pointsMode: $pointsMode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitorsRowsTable extends VisitorsRows
    with TableInfo<$VisitorsRowsTable, VisitorsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitorsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isFinishedMeta = const VerificationMeta(
    'isFinished',
  );
  @override
  late final GeneratedColumn<bool> isFinished = GeneratedColumn<bool>(
    'is_finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_finished" IN (0, 1))',
    ),
  );
  static const VerificationMeta _namesMeta = const VerificationMeta('names');
  @override
  late final GeneratedColumn<String> names = GeneratedColumn<String>(
    'names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [isFinished, names];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visitors_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisitorsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_finished')) {
      context.handle(
        _isFinishedMeta,
        isFinished.isAcceptableOrUnknown(data['is_finished']!, _isFinishedMeta),
      );
    } else if (isInserting) {
      context.missing(_isFinishedMeta);
    }
    if (data.containsKey('names')) {
      context.handle(
        _namesMeta,
        names.isAcceptableOrUnknown(data['names']!, _namesMeta),
      );
    } else if (isInserting) {
      context.missing(_namesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {isFinished};
  @override
  VisitorsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitorsRow(
      isFinished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_finished'],
      )!,
      names: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}names'],
      )!,
    );
  }

  @override
  $VisitorsRowsTable createAlias(String alias) {
    return $VisitorsRowsTable(attachedDatabase, alias);
  }
}

class VisitorsRow extends DataClass implements Insertable<VisitorsRow> {
  final bool isFinished;
  final String names;
  const VisitorsRow({required this.isFinished, required this.names});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_finished'] = Variable<bool>(isFinished);
    map['names'] = Variable<String>(names);
    return map;
  }

  VisitorsRowsCompanion toCompanion(bool nullToAbsent) {
    return VisitorsRowsCompanion(
      isFinished: Value(isFinished),
      names: Value(names),
    );
  }

  factory VisitorsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitorsRow(
      isFinished: serializer.fromJson<bool>(json['isFinished']),
      names: serializer.fromJson<String>(json['names']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isFinished': serializer.toJson<bool>(isFinished),
      'names': serializer.toJson<String>(names),
    };
  }

  VisitorsRow copyWith({bool? isFinished, String? names}) => VisitorsRow(
    isFinished: isFinished ?? this.isFinished,
    names: names ?? this.names,
  );
  VisitorsRow copyWithCompanion(VisitorsRowsCompanion data) {
    return VisitorsRow(
      isFinished: data.isFinished.present
          ? data.isFinished.value
          : this.isFinished,
      names: data.names.present ? data.names.value : this.names,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitorsRow(')
          ..write('isFinished: $isFinished, ')
          ..write('names: $names')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(isFinished, names);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitorsRow &&
          other.isFinished == this.isFinished &&
          other.names == this.names);
}

class VisitorsRowsCompanion extends UpdateCompanion<VisitorsRow> {
  final Value<bool> isFinished;
  final Value<String> names;
  final Value<int> rowid;
  const VisitorsRowsCompanion({
    this.isFinished = const Value.absent(),
    this.names = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitorsRowsCompanion.insert({
    required bool isFinished,
    required String names,
    this.rowid = const Value.absent(),
  }) : isFinished = Value(isFinished),
       names = Value(names);
  static Insertable<VisitorsRow> custom({
    Expression<bool>? isFinished,
    Expression<String>? names,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isFinished != null) 'is_finished': isFinished,
      if (names != null) 'names': names,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitorsRowsCompanion copyWith({
    Value<bool>? isFinished,
    Value<String>? names,
    Value<int>? rowid,
  }) {
    return VisitorsRowsCompanion(
      isFinished: isFinished ?? this.isFinished,
      names: names ?? this.names,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isFinished.present) {
      map['is_finished'] = Variable<bool>(isFinished.value);
    }
    if (names.present) {
      map['names'] = Variable<String>(names.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitorsRowsCompanion(')
          ..write('isFinished: $isFinished, ')
          ..write('names: $names, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongBackgroundRowsTable extends SongBackgroundRows
    with TableInfo<$SongBackgroundRowsTable, SongBackgroundRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongBackgroundRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES song_rows (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _backgroundMeta = const VerificationMeta(
    'background',
  );
  @override
  late final GeneratedColumn<String> background = GeneratedColumn<String>(
    'background',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [songId, background];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'song_background_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongBackgroundRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('background')) {
      context.handle(
        _backgroundMeta,
        background.isAcceptableOrUnknown(data['background']!, _backgroundMeta),
      );
    } else if (isInserting) {
      context.missing(_backgroundMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {songId};
  @override
  SongBackgroundRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongBackgroundRow(
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      background: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background'],
      )!,
    );
  }

  @override
  $SongBackgroundRowsTable createAlias(String alias) {
    return $SongBackgroundRowsTable(attachedDatabase, alias);
  }
}

class SongBackgroundRow extends DataClass
    implements Insertable<SongBackgroundRow> {
  final String songId;
  final String background;
  const SongBackgroundRow({required this.songId, required this.background});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['song_id'] = Variable<String>(songId);
    map['background'] = Variable<String>(background);
    return map;
  }

  SongBackgroundRowsCompanion toCompanion(bool nullToAbsent) {
    return SongBackgroundRowsCompanion(
      songId: Value(songId),
      background: Value(background),
    );
  }

  factory SongBackgroundRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongBackgroundRow(
      songId: serializer.fromJson<String>(json['songId']),
      background: serializer.fromJson<String>(json['background']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'songId': serializer.toJson<String>(songId),
      'background': serializer.toJson<String>(background),
    };
  }

  SongBackgroundRow copyWith({String? songId, String? background}) =>
      SongBackgroundRow(
        songId: songId ?? this.songId,
        background: background ?? this.background,
      );
  SongBackgroundRow copyWithCompanion(SongBackgroundRowsCompanion data) {
    return SongBackgroundRow(
      songId: data.songId.present ? data.songId.value : this.songId,
      background: data.background.present
          ? data.background.value
          : this.background,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongBackgroundRow(')
          ..write('songId: $songId, ')
          ..write('background: $background')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(songId, background);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongBackgroundRow &&
          other.songId == this.songId &&
          other.background == this.background);
}

class SongBackgroundRowsCompanion extends UpdateCompanion<SongBackgroundRow> {
  final Value<String> songId;
  final Value<String> background;
  final Value<int> rowid;
  const SongBackgroundRowsCompanion({
    this.songId = const Value.absent(),
    this.background = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongBackgroundRowsCompanion.insert({
    required String songId,
    required String background,
    this.rowid = const Value.absent(),
  }) : songId = Value(songId),
       background = Value(background);
  static Insertable<SongBackgroundRow> custom({
    Expression<String>? songId,
    Expression<String>? background,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (songId != null) 'song_id': songId,
      if (background != null) 'background': background,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongBackgroundRowsCompanion copyWith({
    Value<String>? songId,
    Value<String>? background,
    Value<int>? rowid,
  }) {
    return SongBackgroundRowsCompanion(
      songId: songId ?? this.songId,
      background: background ?? this.background,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (background.present) {
      map['background'] = Variable<String>(background.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongBackgroundRowsCompanion(')
          ..write('songId: $songId, ')
          ..write('background: $background, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceItemRowsTable extends ServiceItemRows
    with TableInfo<$ServiceItemRowsTable, ServiceItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceItemRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<String> contentId = GeneratedColumn<String>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ServiceSection?, String> section =
      GeneratedColumn<String>(
        'section',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ServiceSection?>(
        $ServiceItemRowsTable.$convertersectionn,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fragmentsMeta = const VerificationMeta(
    'fragments',
  );
  @override
  late final GeneratedColumn<String> fragments = GeneratedColumn<String>(
    'fragments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalMeta = const VerificationMeta(
    'interval',
  );
  @override
  late final GeneratedColumn<int> interval = GeneratedColumn<int>(
    'interval',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFinishedMeta = const VerificationMeta(
    'isFinished',
  );
  @override
  late final GeneratedColumn<bool> isFinished = GeneratedColumn<bool>(
    'is_finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_finished" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    position,
    module,
    contentId,
    section,
    title,
    fragments,
    interval,
    isFinished,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_item_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('module')) {
      context.handle(
        _moduleMeta,
        module.isAcceptableOrUnknown(data['module']!, _moduleMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('fragments')) {
      context.handle(
        _fragmentsMeta,
        fragments.isAcceptableOrUnknown(data['fragments']!, _fragmentsMeta),
      );
    }
    if (data.containsKey('interval')) {
      context.handle(
        _intervalMeta,
        interval.isAcceptableOrUnknown(data['interval']!, _intervalMeta),
      );
    }
    if (data.containsKey('is_finished')) {
      context.handle(
        _isFinishedMeta,
        isFinished.isAcceptableOrUnknown(data['is_finished']!, _isFinishedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_id'],
      )!,
      section: $ServiceItemRowsTable.$convertersectionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}section'],
        ),
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      fragments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fragments'],
      ),
      interval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval'],
      ),
      isFinished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_finished'],
      )!,
    );
  }

  @override
  $ServiceItemRowsTable createAlias(String alias) {
    return $ServiceItemRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ServiceSection, String, String> $convertersection =
      const EnumNameConverter<ServiceSection>(ServiceSection.values);
  static JsonTypeConverter2<ServiceSection?, String?, String?>
  $convertersectionn = JsonTypeConverter2.asNullable($convertersection);
}

class ServiceItemRow extends DataClass implements Insertable<ServiceItemRow> {
  final int id;
  final int position;
  final String module;
  final String contentId;
  final ServiceSection? section;
  final String? title;
  final String? fragments;
  final int? interval;
  final bool isFinished;
  const ServiceItemRow({
    required this.id,
    required this.position,
    required this.module,
    required this.contentId,
    this.section,
    this.title,
    this.fragments,
    this.interval,
    required this.isFinished,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['position'] = Variable<int>(position);
    map['module'] = Variable<String>(module);
    map['content_id'] = Variable<String>(contentId);
    if (!nullToAbsent || section != null) {
      map['section'] = Variable<String>(
        $ServiceItemRowsTable.$convertersectionn.toSql(section),
      );
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || fragments != null) {
      map['fragments'] = Variable<String>(fragments);
    }
    if (!nullToAbsent || interval != null) {
      map['interval'] = Variable<int>(interval);
    }
    map['is_finished'] = Variable<bool>(isFinished);
    return map;
  }

  ServiceItemRowsCompanion toCompanion(bool nullToAbsent) {
    return ServiceItemRowsCompanion(
      id: Value(id),
      position: Value(position),
      module: Value(module),
      contentId: Value(contentId),
      section: section == null && nullToAbsent
          ? const Value.absent()
          : Value(section),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      fragments: fragments == null && nullToAbsent
          ? const Value.absent()
          : Value(fragments),
      interval: interval == null && nullToAbsent
          ? const Value.absent()
          : Value(interval),
      isFinished: Value(isFinished),
    );
  }

  factory ServiceItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceItemRow(
      id: serializer.fromJson<int>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      module: serializer.fromJson<String>(json['module']),
      contentId: serializer.fromJson<String>(json['contentId']),
      section: $ServiceItemRowsTable.$convertersectionn.fromJson(
        serializer.fromJson<String?>(json['section']),
      ),
      title: serializer.fromJson<String?>(json['title']),
      fragments: serializer.fromJson<String?>(json['fragments']),
      interval: serializer.fromJson<int?>(json['interval']),
      isFinished: serializer.fromJson<bool>(json['isFinished']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'position': serializer.toJson<int>(position),
      'module': serializer.toJson<String>(module),
      'contentId': serializer.toJson<String>(contentId),
      'section': serializer.toJson<String?>(
        $ServiceItemRowsTable.$convertersectionn.toJson(section),
      ),
      'title': serializer.toJson<String?>(title),
      'fragments': serializer.toJson<String?>(fragments),
      'interval': serializer.toJson<int?>(interval),
      'isFinished': serializer.toJson<bool>(isFinished),
    };
  }

  ServiceItemRow copyWith({
    int? id,
    int? position,
    String? module,
    String? contentId,
    Value<ServiceSection?> section = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> fragments = const Value.absent(),
    Value<int?> interval = const Value.absent(),
    bool? isFinished,
  }) => ServiceItemRow(
    id: id ?? this.id,
    position: position ?? this.position,
    module: module ?? this.module,
    contentId: contentId ?? this.contentId,
    section: section.present ? section.value : this.section,
    title: title.present ? title.value : this.title,
    fragments: fragments.present ? fragments.value : this.fragments,
    interval: interval.present ? interval.value : this.interval,
    isFinished: isFinished ?? this.isFinished,
  );
  ServiceItemRow copyWithCompanion(ServiceItemRowsCompanion data) {
    return ServiceItemRow(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      module: data.module.present ? data.module.value : this.module,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      section: data.section.present ? data.section.value : this.section,
      title: data.title.present ? data.title.value : this.title,
      fragments: data.fragments.present ? data.fragments.value : this.fragments,
      interval: data.interval.present ? data.interval.value : this.interval,
      isFinished: data.isFinished.present
          ? data.isFinished.value
          : this.isFinished,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceItemRow(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('module: $module, ')
          ..write('contentId: $contentId, ')
          ..write('section: $section, ')
          ..write('title: $title, ')
          ..write('fragments: $fragments, ')
          ..write('interval: $interval, ')
          ..write('isFinished: $isFinished')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    position,
    module,
    contentId,
    section,
    title,
    fragments,
    interval,
    isFinished,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceItemRow &&
          other.id == this.id &&
          other.position == this.position &&
          other.module == this.module &&
          other.contentId == this.contentId &&
          other.section == this.section &&
          other.title == this.title &&
          other.fragments == this.fragments &&
          other.interval == this.interval &&
          other.isFinished == this.isFinished);
}

class ServiceItemRowsCompanion extends UpdateCompanion<ServiceItemRow> {
  final Value<int> id;
  final Value<int> position;
  final Value<String> module;
  final Value<String> contentId;
  final Value<ServiceSection?> section;
  final Value<String?> title;
  final Value<String?> fragments;
  final Value<int?> interval;
  final Value<bool> isFinished;
  const ServiceItemRowsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.module = const Value.absent(),
    this.contentId = const Value.absent(),
    this.section = const Value.absent(),
    this.title = const Value.absent(),
    this.fragments = const Value.absent(),
    this.interval = const Value.absent(),
    this.isFinished = const Value.absent(),
  });
  ServiceItemRowsCompanion.insert({
    this.id = const Value.absent(),
    required int position,
    required String module,
    required String contentId,
    this.section = const Value.absent(),
    this.title = const Value.absent(),
    this.fragments = const Value.absent(),
    this.interval = const Value.absent(),
    this.isFinished = const Value.absent(),
  }) : position = Value(position),
       module = Value(module),
       contentId = Value(contentId);
  static Insertable<ServiceItemRow> custom({
    Expression<int>? id,
    Expression<int>? position,
    Expression<String>? module,
    Expression<String>? contentId,
    Expression<String>? section,
    Expression<String>? title,
    Expression<String>? fragments,
    Expression<int>? interval,
    Expression<bool>? isFinished,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (module != null) 'module': module,
      if (contentId != null) 'content_id': contentId,
      if (section != null) 'section': section,
      if (title != null) 'title': title,
      if (fragments != null) 'fragments': fragments,
      if (interval != null) 'interval': interval,
      if (isFinished != null) 'is_finished': isFinished,
    });
  }

  ServiceItemRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? position,
    Value<String>? module,
    Value<String>? contentId,
    Value<ServiceSection?>? section,
    Value<String?>? title,
    Value<String?>? fragments,
    Value<int?>? interval,
    Value<bool>? isFinished,
  }) {
    return ServiceItemRowsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      module: module ?? this.module,
      contentId: contentId ?? this.contentId,
      section: section ?? this.section,
      title: title ?? this.title,
      fragments: fragments ?? this.fragments,
      interval: interval ?? this.interval,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<String>(contentId.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(
        $ServiceItemRowsTable.$convertersectionn.toSql(section.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (fragments.present) {
      map['fragments'] = Variable<String>(fragments.value);
    }
    if (interval.present) {
      map['interval'] = Variable<int>(interval.value);
    }
    if (isFinished.present) {
      map['is_finished'] = Variable<bool>(isFinished.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceItemRowsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('module: $module, ')
          ..write('contentId: $contentId, ')
          ..write('section: $section, ')
          ..write('title: $title, ')
          ..write('fragments: $fragments, ')
          ..write('interval: $interval, ')
          ..write('isFinished: $isFinished')
          ..write(')'))
        .toString();
  }
}

class $SessionRowsTable extends SessionRows
    with TableInfo<$SessionRowsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $SessionRowsTable createAlias(String alias) {
    return $SessionRowsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;
  final String data;
  const SessionRow({required this.id, required this.data});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['data'] = Variable<String>(data);
    return map;
  }

  SessionRowsCompanion toCompanion(bool nullToAbsent) {
    return SessionRowsCompanion(id: Value(id), data: Value(data));
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'data': serializer.toJson<String>(data),
    };
  }

  SessionRow copyWith({int? id, String? data}) =>
      SessionRow(id: id ?? this.id, data: data ?? this.data);
  SessionRow copyWithCompanion(SessionRowsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow && other.id == this.id && other.data == this.data);
}

class SessionRowsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<String> data;
  const SessionRowsCompanion({
    this.id = const Value.absent(),
    this.data = const Value.absent(),
  });
  SessionRowsCompanion.insert({
    this.id = const Value.absent(),
    required String data,
  }) : data = Value(data);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<String>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (data != null) 'data': data,
    });
  }

  SessionRowsCompanion copyWith({Value<int>? id, Value<String>? data}) {
    return SessionRowsCompanion(id: id ?? this.id, data: data ?? this.data);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

abstract class _$LibraryDatabase extends GeneratedDatabase {
  _$LibraryDatabase(QueryExecutor e) : super(e);
  $LibraryDatabaseManager get managers => $LibraryDatabaseManager(this);
  late final $SongRowsTable songRows = $SongRowsTable(this);
  late final $SongLabelRowsTable songLabelRows = $SongLabelRowsTable(this);
  late final $AnnouncementRowsTable announcementRows = $AnnouncementRowsTable(
    this,
  );
  late final $SermonRowsTable sermonRows = $SermonRowsTable(this);
  late final $VisitorsRowsTable visitorsRows = $VisitorsRowsTable(this);
  late final $SongBackgroundRowsTable songBackgroundRows =
      $SongBackgroundRowsTable(this);
  late final $ServiceItemRowsTable serviceItemRows = $ServiceItemRowsTable(
    this,
  );
  late final $SessionRowsTable sessionRows = $SessionRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    songRows,
    songLabelRows,
    announcementRows,
    sermonRows,
    visitorsRows,
    songBackgroundRows,
    serviceItemRows,
    sessionRows,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'song_rows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('song_label_rows', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'song_rows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('song_background_rows', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SongRowsTableCreateCompanionBuilder = SongRowsCompanion Function({
  required String id,
  required String title,
  required String lyrics,
  Value<int> rowid,
});
typedef $$SongRowsTableUpdateCompanionBuilder = SongRowsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> lyrics,
  Value<int> rowid,
});

final class $$SongRowsTableReferences
    extends BaseReferences<_$LibraryDatabase, $SongRowsTable, SongRow> {
  $$SongRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SongLabelRowsTable, List<SongLabelRow>>
  _songLabelRowsRefsTable(_$LibraryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.songLabelRows,
        aliasName: 'song_rows__id__song_label_rows__song_id',
      );

  $$SongLabelRowsTableProcessedTableManager get songLabelRowsRefs {
    final manager = $$SongLabelRowsTableTableManager(
      $_db,
      $_db.songLabelRows,
    ).filter((f) => f.songId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_songLabelRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SongBackgroundRowsTable, List<SongBackgroundRow>>
  _songBackgroundRowsRefsTable(_$LibraryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.songBackgroundRows,
        aliasName: 'song_rows__id__song_background_rows__song_id',
      );

  $$SongBackgroundRowsTableProcessedTableManager get songBackgroundRowsRefs {
    final manager = $$SongBackgroundRowsTableTableManager(
      $_db,
      $_db.songBackgroundRows,
    ).filter((f) => f.songId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _songBackgroundRowsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SongRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $SongRowsTable> {
  $$SongRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lyrics => $composableBuilder(
    column: $table.lyrics,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> songLabelRowsRefs(
    Expression<bool> Function($$SongLabelRowsTableFilterComposer f) f,
  ) {
    final $$SongLabelRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.songLabelRows,
      getReferencedColumn: (t) => t.songId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongLabelRowsTableFilterComposer(
            $db: $db,
            $table: $db.songLabelRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> songBackgroundRowsRefs(
    Expression<bool> Function($$SongBackgroundRowsTableFilterComposer f) f,
  ) {
    final $$SongBackgroundRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.songBackgroundRows,
      getReferencedColumn: (t) => t.songId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongBackgroundRowsTableFilterComposer(
            $db: $db,
            $table: $db.songBackgroundRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SongRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $SongRowsTable> {
  $$SongRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lyrics => $composableBuilder(
    column: $table.lyrics,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $SongRowsTable> {
  $$SongRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get lyrics =>
      $composableBuilder(column: $table.lyrics, builder: (column) => column);

  Expression<T> songLabelRowsRefs<T extends Object>(
    Expression<T> Function($$SongLabelRowsTableAnnotationComposer a) f,
  ) {
    final $$SongLabelRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.songLabelRows,
      getReferencedColumn: (t) => t.songId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongLabelRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.songLabelRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> songBackgroundRowsRefs<T extends Object>(
    Expression<T> Function($$SongBackgroundRowsTableAnnotationComposer a) f,
  ) {
    final $$SongBackgroundRowsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.songBackgroundRows,
          getReferencedColumn: (t) => t.songId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SongBackgroundRowsTableAnnotationComposer(
                $db: $db,
                $table: $db.songBackgroundRows,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SongRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $SongRowsTable,
          SongRow,
          $$SongRowsTableFilterComposer,
          $$SongRowsTableOrderingComposer,
          $$SongRowsTableAnnotationComposer,
          $$SongRowsTableCreateCompanionBuilder,
          $$SongRowsTableUpdateCompanionBuilder,
          (SongRow, $$SongRowsTableReferences),
          SongRow,
          PrefetchHooks Function({
            bool songLabelRowsRefs,
            bool songBackgroundRowsRefs,
          })
        > {
  $$SongRowsTableTableManager(_$LibraryDatabase db, $SongRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> lyrics = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongRowsCompanion(
                id: id,
                title: title,
                lyrics: lyrics,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String lyrics,
                Value<int> rowid = const Value.absent(),
              }) => SongRowsCompanion.insert(
                id: id,
                title: title,
                lyrics: lyrics,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongRowsTable, SongRow>(table),
                  $$SongRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({songLabelRowsRefs = false, songBackgroundRowsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (songLabelRowsRefs) db.songLabelRows,
                    if (songBackgroundRowsRefs) db.songBackgroundRows,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (songLabelRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          SongRow,
                          $SongRowsTable,
                          SongLabelRow,
                          $SongLabelRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SongRowsTableReferences
                              ._songLabelRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SongRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).songLabelRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'song_id',
                          typedResults: items,
                        ),
                      if (songBackgroundRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          SongRow,
                          $SongRowsTable,
                          SongBackgroundRow,
                          $SongBackgroundRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SongRowsTableReferences
                              ._songBackgroundRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SongRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).songBackgroundRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'song_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SongRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $SongRowsTable,
      SongRow,
      $$SongRowsTableFilterComposer,
      $$SongRowsTableOrderingComposer,
      $$SongRowsTableAnnotationComposer,
      $$SongRowsTableCreateCompanionBuilder,
      $$SongRowsTableUpdateCompanionBuilder,
      (SongRow, $$SongRowsTableReferences),
      SongRow,
      PrefetchHooks Function({
        bool songLabelRowsRefs,
        bool songBackgroundRowsRefs,
      })
    >;
typedef $$SongLabelRowsTableCreateCompanionBuilder =
    SongLabelRowsCompanion Function({
      required String songId,
      required SongLabelKind kind,
      required int position,
      required String name,
      Value<int> rowid,
    });
typedef $$SongLabelRowsTableUpdateCompanionBuilder =
    SongLabelRowsCompanion Function({
      Value<String> songId,
      Value<SongLabelKind> kind,
      Value<int> position,
      Value<String> name,
      Value<int> rowid,
    });

final class $$SongLabelRowsTableReferences
    extends
        BaseReferences<_$LibraryDatabase, $SongLabelRowsTable, SongLabelRow> {
  $$SongLabelRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SongRowsTable _songIdTable(_$LibraryDatabase db) =>
      db.songRows.createAlias('song_label_rows__song_id__song_rows__id');

  $$SongRowsTableProcessedTableManager get songId {
    final $_column = $_itemColumn<String>('song_id')!;

    final manager = $$SongRowsTableTableManager(
      $_db,
      $_db.songRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_songIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SongLabelRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $SongLabelRowsTable> {
  $$SongLabelRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<SongLabelKind, SongLabelKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$SongRowsTableFilterComposer get songId {
    final $$SongRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.songId,
      referencedTable: $db.songRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongRowsTableFilterComposer(
            $db: $db,
            $table: $db.songRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SongLabelRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $SongLabelRowsTable> {
  $$SongLabelRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$SongRowsTableOrderingComposer get songId {
    final $$SongRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.songId,
      referencedTable: $db.songRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongRowsTableOrderingComposer(
            $db: $db,
            $table: $db.songRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SongLabelRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $SongLabelRowsTable> {
  $$SongLabelRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<SongLabelKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$SongRowsTableAnnotationComposer get songId {
    final $$SongRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.songId,
      referencedTable: $db.songRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.songRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SongLabelRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $SongLabelRowsTable,
          SongLabelRow,
          $$SongLabelRowsTableFilterComposer,
          $$SongLabelRowsTableOrderingComposer,
          $$SongLabelRowsTableAnnotationComposer,
          $$SongLabelRowsTableCreateCompanionBuilder,
          $$SongLabelRowsTableUpdateCompanionBuilder,
          (SongLabelRow, $$SongLabelRowsTableReferences),
          SongLabelRow,
          PrefetchHooks Function({bool songId})
        > {
  $$SongLabelRowsTableTableManager(
    _$LibraryDatabase db,
    $SongLabelRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongLabelRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongLabelRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongLabelRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> songId = const Value.absent(),
                Value<SongLabelKind> kind = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongLabelRowsCompanion(
                songId: songId,
                kind: kind,
                position: position,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String songId,
                required SongLabelKind kind,
                required int position,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => SongLabelRowsCompanion.insert(
                songId: songId,
                kind: kind,
                position: position,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongLabelRowsTable, SongLabelRow>(table),
                  $$SongLabelRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({songId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (songId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.songId,
                        referencedTable: $$SongLabelRowsTableReferences
                            ._songIdTable(db),
                        referencedColumn: $$SongLabelRowsTableReferences
                            ._songIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SongLabelRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $SongLabelRowsTable,
      SongLabelRow,
      $$SongLabelRowsTableFilterComposer,
      $$SongLabelRowsTableOrderingComposer,
      $$SongLabelRowsTableAnnotationComposer,
      $$SongLabelRowsTableCreateCompanionBuilder,
      $$SongLabelRowsTableUpdateCompanionBuilder,
      (SongLabelRow, $$SongLabelRowsTableReferences),
      SongLabelRow,
      PrefetchHooks Function({bool songId})
    >;
typedef $$AnnouncementRowsTableCreateCompanionBuilder =
    AnnouncementRowsCompanion Function({
      required String id,
      required String title,
      required String body,
      Value<String?> expiresOn,
      Value<bool> isFinished,
      Value<String> kind,
      Value<int> rowid,
    });
typedef $$AnnouncementRowsTableUpdateCompanionBuilder =
    AnnouncementRowsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> body,
      Value<String?> expiresOn,
      Value<bool> isFinished,
      Value<String> kind,
      Value<int> rowid,
    });

class $$AnnouncementRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $AnnouncementRowsTable> {
  $$AnnouncementRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnnouncementRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $AnnouncementRowsTable> {
  $$AnnouncementRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnouncementRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $AnnouncementRowsTable> {
  $$AnnouncementRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$AnnouncementRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $AnnouncementRowsTable,
          AnnouncementRow,
          $$AnnouncementRowsTableFilterComposer,
          $$AnnouncementRowsTableOrderingComposer,
          $$AnnouncementRowsTableAnnotationComposer,
          $$AnnouncementRowsTableCreateCompanionBuilder,
          $$AnnouncementRowsTableUpdateCompanionBuilder,
          (
            AnnouncementRow,
            BaseReferences<
              _$LibraryDatabase,
              $AnnouncementRowsTable,
              AnnouncementRow
            >,
          ),
          AnnouncementRow,
          PrefetchHooks Function()
        > {
  $$AnnouncementRowsTableTableManager(
    _$LibraryDatabase db,
    $AnnouncementRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnouncementRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnouncementRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnouncementRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> expiresOn = const Value.absent(),
                Value<bool> isFinished = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementRowsCompanion(
                id: id,
                title: title,
                body: body,
                expiresOn: expiresOn,
                isFinished: isFinished,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String body,
                Value<String?> expiresOn = const Value.absent(),
                Value<bool> isFinished = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnouncementRowsCompanion.insert(
                id: id,
                title: title,
                body: body,
                expiresOn: expiresOn,
                isFinished: isFinished,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnnouncementRowsTable, AnnouncementRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $AnnouncementRowsTable,
                    AnnouncementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnnouncementRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $AnnouncementRowsTable,
      AnnouncementRow,
      $$AnnouncementRowsTableFilterComposer,
      $$AnnouncementRowsTableOrderingComposer,
      $$AnnouncementRowsTableAnnotationComposer,
      $$AnnouncementRowsTableCreateCompanionBuilder,
      $$AnnouncementRowsTableUpdateCompanionBuilder,
      (
        AnnouncementRow,
        BaseReferences<
          _$LibraryDatabase,
          $AnnouncementRowsTable,
          AnnouncementRow
        >,
      ),
      AnnouncementRow,
      PrefetchHooks Function()
    >;
typedef $$SermonRowsTableCreateCompanionBuilder = SermonRowsCompanion Function({
  required bool isFinished,
  required String topic,
  required String preacher,
  Value<String> points,
  Value<String?> title,
  Value<String> design,
  Value<String> pointsMode,
  Value<int> rowid,
});
typedef $$SermonRowsTableUpdateCompanionBuilder = SermonRowsCompanion Function({
  Value<bool> isFinished,
  Value<String> topic,
  Value<String> preacher,
  Value<String> points,
  Value<String?> title,
  Value<String> design,
  Value<String> pointsMode,
  Value<int> rowid,
});

class $$SermonRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $SermonRowsTable> {
  $$SermonRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preacher => $composableBuilder(
    column: $table.preacher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get design => $composableBuilder(
    column: $table.design,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pointsMode => $composableBuilder(
    column: $table.pointsMode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SermonRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $SermonRowsTable> {
  $$SermonRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preacher => $composableBuilder(
    column: $table.preacher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get design => $composableBuilder(
    column: $table.design,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pointsMode => $composableBuilder(
    column: $table.pointsMode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SermonRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $SermonRowsTable> {
  $$SermonRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => column,
  );

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get preacher =>
      $composableBuilder(column: $table.preacher, builder: (column) => column);

  GeneratedColumn<String> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get design =>
      $composableBuilder(column: $table.design, builder: (column) => column);

  GeneratedColumn<String> get pointsMode => $composableBuilder(
    column: $table.pointsMode,
    builder: (column) => column,
  );
}

class $$SermonRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $SermonRowsTable,
          SermonRow,
          $$SermonRowsTableFilterComposer,
          $$SermonRowsTableOrderingComposer,
          $$SermonRowsTableAnnotationComposer,
          $$SermonRowsTableCreateCompanionBuilder,
          $$SermonRowsTableUpdateCompanionBuilder,
          (
            SermonRow,
            BaseReferences<_$LibraryDatabase, $SermonRowsTable, SermonRow>,
          ),
          SermonRow,
          PrefetchHooks Function()
        > {
  $$SermonRowsTableTableManager(_$LibraryDatabase db, $SermonRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SermonRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SermonRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SermonRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isFinished = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<String> preacher = const Value.absent(),
                Value<String> points = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> design = const Value.absent(),
                Value<String> pointsMode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SermonRowsCompanion(
                isFinished: isFinished,
                topic: topic,
                preacher: preacher,
                points: points,
                title: title,
                design: design,
                pointsMode: pointsMode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required bool isFinished,
                required String topic,
                required String preacher,
                Value<String> points = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> design = const Value.absent(),
                Value<String> pointsMode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SermonRowsCompanion.insert(
                isFinished: isFinished,
                topic: topic,
                preacher: preacher,
                points: points,
                title: title,
                design: design,
                pointsMode: pointsMode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SermonRowsTable, SermonRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $SermonRowsTable,
                    SermonRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SermonRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $SermonRowsTable,
      SermonRow,
      $$SermonRowsTableFilterComposer,
      $$SermonRowsTableOrderingComposer,
      $$SermonRowsTableAnnotationComposer,
      $$SermonRowsTableCreateCompanionBuilder,
      $$SermonRowsTableUpdateCompanionBuilder,
      (
        SermonRow,
        BaseReferences<_$LibraryDatabase, $SermonRowsTable, SermonRow>,
      ),
      SermonRow,
      PrefetchHooks Function()
    >;
typedef $$VisitorsRowsTableCreateCompanionBuilder =
    VisitorsRowsCompanion Function({
      required bool isFinished,
      required String names,
      Value<int> rowid,
    });
typedef $$VisitorsRowsTableUpdateCompanionBuilder =
    VisitorsRowsCompanion Function({
      Value<bool> isFinished,
      Value<String> names,
      Value<int> rowid,
    });

class $$VisitorsRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $VisitorsRowsTable> {
  $$VisitorsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get names => $composableBuilder(
    column: $table.names,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitorsRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $VisitorsRowsTable> {
  $$VisitorsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get names => $composableBuilder(
    column: $table.names,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitorsRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $VisitorsRowsTable> {
  $$VisitorsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => column,
  );

  GeneratedColumn<String> get names =>
      $composableBuilder(column: $table.names, builder: (column) => column);
}

class $$VisitorsRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $VisitorsRowsTable,
          VisitorsRow,
          $$VisitorsRowsTableFilterComposer,
          $$VisitorsRowsTableOrderingComposer,
          $$VisitorsRowsTableAnnotationComposer,
          $$VisitorsRowsTableCreateCompanionBuilder,
          $$VisitorsRowsTableUpdateCompanionBuilder,
          (
            VisitorsRow,
            BaseReferences<_$LibraryDatabase, $VisitorsRowsTable, VisitorsRow>,
          ),
          VisitorsRow,
          PrefetchHooks Function()
        > {
  $$VisitorsRowsTableTableManager(
    _$LibraryDatabase db,
    $VisitorsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitorsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitorsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitorsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> isFinished = const Value.absent(),
                Value<String> names = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitorsRowsCompanion(
                isFinished: isFinished,
                names: names,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required bool isFinished,
                required String names,
                Value<int> rowid = const Value.absent(),
              }) => VisitorsRowsCompanion.insert(
                isFinished: isFinished,
                names: names,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitorsRowsTable, VisitorsRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $VisitorsRowsTable,
                    VisitorsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisitorsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $VisitorsRowsTable,
      VisitorsRow,
      $$VisitorsRowsTableFilterComposer,
      $$VisitorsRowsTableOrderingComposer,
      $$VisitorsRowsTableAnnotationComposer,
      $$VisitorsRowsTableCreateCompanionBuilder,
      $$VisitorsRowsTableUpdateCompanionBuilder,
      (
        VisitorsRow,
        BaseReferences<_$LibraryDatabase, $VisitorsRowsTable, VisitorsRow>,
      ),
      VisitorsRow,
      PrefetchHooks Function()
    >;
typedef $$SongBackgroundRowsTableCreateCompanionBuilder =
    SongBackgroundRowsCompanion Function({
      required String songId,
      required String background,
      Value<int> rowid,
    });
typedef $$SongBackgroundRowsTableUpdateCompanionBuilder =
    SongBackgroundRowsCompanion Function({
      Value<String> songId,
      Value<String> background,
      Value<int> rowid,
    });

final class $$SongBackgroundRowsTableReferences
    extends
        BaseReferences<
          _$LibraryDatabase,
          $SongBackgroundRowsTable,
          SongBackgroundRow
        > {
  $$SongBackgroundRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SongRowsTable _songIdTable(_$LibraryDatabase db) =>
      db.songRows.createAlias('song_background_rows__song_id__song_rows__id');

  $$SongRowsTableProcessedTableManager get songId {
    final $_column = $_itemColumn<String>('song_id')!;

    final manager = $$SongRowsTableTableManager(
      $_db,
      $_db.songRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_songIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SongBackgroundRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $SongBackgroundRowsTable> {
  $$SongBackgroundRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get background => $composableBuilder(
    column: $table.background,
    builder: (column) => ColumnFilters(column),
  );

  $$SongRowsTableFilterComposer get songId {
    final $$SongRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.songId,
      referencedTable: $db.songRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongRowsTableFilterComposer(
            $db: $db,
            $table: $db.songRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SongBackgroundRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $SongBackgroundRowsTable> {
  $$SongBackgroundRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get background => $composableBuilder(
    column: $table.background,
    builder: (column) => ColumnOrderings(column),
  );

  $$SongRowsTableOrderingComposer get songId {
    final $$SongRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.songId,
      referencedTable: $db.songRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongRowsTableOrderingComposer(
            $db: $db,
            $table: $db.songRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SongBackgroundRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $SongBackgroundRowsTable> {
  $$SongBackgroundRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get background => $composableBuilder(
    column: $table.background,
    builder: (column) => column,
  );

  $$SongRowsTableAnnotationComposer get songId {
    final $$SongRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.songId,
      referencedTable: $db.songRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SongRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.songRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SongBackgroundRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $SongBackgroundRowsTable,
          SongBackgroundRow,
          $$SongBackgroundRowsTableFilterComposer,
          $$SongBackgroundRowsTableOrderingComposer,
          $$SongBackgroundRowsTableAnnotationComposer,
          $$SongBackgroundRowsTableCreateCompanionBuilder,
          $$SongBackgroundRowsTableUpdateCompanionBuilder,
          (SongBackgroundRow, $$SongBackgroundRowsTableReferences),
          SongBackgroundRow,
          PrefetchHooks Function({bool songId})
        > {
  $$SongBackgroundRowsTableTableManager(
    _$LibraryDatabase db,
    $SongBackgroundRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongBackgroundRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongBackgroundRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongBackgroundRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> songId = const Value.absent(),
                Value<String> background = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongBackgroundRowsCompanion(
                songId: songId,
                background: background,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String songId,
                required String background,
                Value<int> rowid = const Value.absent(),
              }) => SongBackgroundRowsCompanion.insert(
                songId: songId,
                background: background,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongBackgroundRowsTable, SongBackgroundRow>(
                    table,
                  ),
                  $$SongBackgroundRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({songId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (songId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.songId,
                        referencedTable: $$SongBackgroundRowsTableReferences
                            ._songIdTable(db),
                        referencedColumn: $$SongBackgroundRowsTableReferences
                            ._songIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SongBackgroundRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $SongBackgroundRowsTable,
      SongBackgroundRow,
      $$SongBackgroundRowsTableFilterComposer,
      $$SongBackgroundRowsTableOrderingComposer,
      $$SongBackgroundRowsTableAnnotationComposer,
      $$SongBackgroundRowsTableCreateCompanionBuilder,
      $$SongBackgroundRowsTableUpdateCompanionBuilder,
      (SongBackgroundRow, $$SongBackgroundRowsTableReferences),
      SongBackgroundRow,
      PrefetchHooks Function({bool songId})
    >;
typedef $$ServiceItemRowsTableCreateCompanionBuilder =
    ServiceItemRowsCompanion Function({
      Value<int> id,
      required int position,
      required String module,
      required String contentId,
      Value<ServiceSection?> section,
      Value<String?> title,
      Value<String?> fragments,
      Value<int?> interval,
      Value<bool> isFinished,
    });
typedef $$ServiceItemRowsTableUpdateCompanionBuilder =
    ServiceItemRowsCompanion Function({
      Value<int> id,
      Value<int> position,
      Value<String> module,
      Value<String> contentId,
      Value<ServiceSection?> section,
      Value<String?> title,
      Value<String?> fragments,
      Value<int?> interval,
      Value<bool> isFinished,
    });

class $$ServiceItemRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $ServiceItemRowsTable> {
  $$ServiceItemRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ServiceSection?, ServiceSection, String>
  get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fragments => $composableBuilder(
    column: $table.fragments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interval => $composableBuilder(
    column: $table.interval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServiceItemRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $ServiceItemRowsTable> {
  $$ServiceItemRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fragments => $composableBuilder(
    column: $table.fragments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interval => $composableBuilder(
    column: $table.interval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServiceItemRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $ServiceItemRowsTable> {
  $$ServiceItemRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get contentId =>
      $composableBuilder(column: $table.contentId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ServiceSection?, String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get fragments =>
      $composableBuilder(column: $table.fragments, builder: (column) => column);

  GeneratedColumn<int> get interval =>
      $composableBuilder(column: $table.interval, builder: (column) => column);

  GeneratedColumn<bool> get isFinished => $composableBuilder(
    column: $table.isFinished,
    builder: (column) => column,
  );
}

class $$ServiceItemRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $ServiceItemRowsTable,
          ServiceItemRow,
          $$ServiceItemRowsTableFilterComposer,
          $$ServiceItemRowsTableOrderingComposer,
          $$ServiceItemRowsTableAnnotationComposer,
          $$ServiceItemRowsTableCreateCompanionBuilder,
          $$ServiceItemRowsTableUpdateCompanionBuilder,
          (
            ServiceItemRow,
            BaseReferences<
              _$LibraryDatabase,
              $ServiceItemRowsTable,
              ServiceItemRow
            >,
          ),
          ServiceItemRow,
          PrefetchHooks Function()
        > {
  $$ServiceItemRowsTableTableManager(
    _$LibraryDatabase db,
    $ServiceItemRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceItemRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceItemRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceItemRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<String> contentId = const Value.absent(),
                Value<ServiceSection?> section = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> fragments = const Value.absent(),
                Value<int?> interval = const Value.absent(),
                Value<bool> isFinished = const Value.absent(),
              }) => ServiceItemRowsCompanion(
                id: id,
                position: position,
                module: module,
                contentId: contentId,
                section: section,
                title: title,
                fragments: fragments,
                interval: interval,
                isFinished: isFinished,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int position,
                required String module,
                required String contentId,
                Value<ServiceSection?> section = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> fragments = const Value.absent(),
                Value<int?> interval = const Value.absent(),
                Value<bool> isFinished = const Value.absent(),
              }) => ServiceItemRowsCompanion.insert(
                id: id,
                position: position,
                module: module,
                contentId: contentId,
                section: section,
                title: title,
                fragments: fragments,
                interval: interval,
                isFinished: isFinished,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceItemRowsTable, ServiceItemRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $ServiceItemRowsTable,
                    ServiceItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServiceItemRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $ServiceItemRowsTable,
      ServiceItemRow,
      $$ServiceItemRowsTableFilterComposer,
      $$ServiceItemRowsTableOrderingComposer,
      $$ServiceItemRowsTableAnnotationComposer,
      $$ServiceItemRowsTableCreateCompanionBuilder,
      $$ServiceItemRowsTableUpdateCompanionBuilder,
      (
        ServiceItemRow,
        BaseReferences<
          _$LibraryDatabase,
          $ServiceItemRowsTable,
          ServiceItemRow
        >,
      ),
      ServiceItemRow,
      PrefetchHooks Function()
    >;
typedef $$SessionRowsTableCreateCompanionBuilder =
    SessionRowsCompanion Function({Value<int> id, required String data});
typedef $$SessionRowsTableUpdateCompanionBuilder =
    SessionRowsCompanion Function({Value<int> id, Value<String> data});

class $$SessionRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $SessionRowsTable> {
  $$SessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $SessionRowsTable> {
  $$SessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $SessionRowsTable> {
  $$SessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$SessionRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $SessionRowsTable,
          SessionRow,
          $$SessionRowsTableFilterComposer,
          $$SessionRowsTableOrderingComposer,
          $$SessionRowsTableAnnotationComposer,
          $$SessionRowsTableCreateCompanionBuilder,
          $$SessionRowsTableUpdateCompanionBuilder,
          (
            SessionRow,
            BaseReferences<_$LibraryDatabase, $SessionRowsTable, SessionRow>,
          ),
          SessionRow,
          PrefetchHooks Function()
        > {
  $$SessionRowsTableTableManager(_$LibraryDatabase db, $SessionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> data = const Value.absent(),
          }) => SessionRowsCompanion(id: id, data: data),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String data,
          }) => SessionRowsCompanion.insert(id: id, data: data),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionRowsTable, SessionRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $SessionRowsTable,
                    SessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $SessionRowsTable,
      SessionRow,
      $$SessionRowsTableFilterComposer,
      $$SessionRowsTableOrderingComposer,
      $$SessionRowsTableAnnotationComposer,
      $$SessionRowsTableCreateCompanionBuilder,
      $$SessionRowsTableUpdateCompanionBuilder,
      (
        SessionRow,
        BaseReferences<_$LibraryDatabase, $SessionRowsTable, SessionRow>,
      ),
      SessionRow,
      PrefetchHooks Function()
    >;

class $LibraryDatabaseManager {
  final _$LibraryDatabase _db;
  $LibraryDatabaseManager(this._db);
  $$SongRowsTableTableManager get songRows =>
      $$SongRowsTableTableManager(_db, _db.songRows);
  $$SongLabelRowsTableTableManager get songLabelRows =>
      $$SongLabelRowsTableTableManager(_db, _db.songLabelRows);
  $$AnnouncementRowsTableTableManager get announcementRows =>
      $$AnnouncementRowsTableTableManager(_db, _db.announcementRows);
  $$SermonRowsTableTableManager get sermonRows =>
      $$SermonRowsTableTableManager(_db, _db.sermonRows);
  $$VisitorsRowsTableTableManager get visitorsRows =>
      $$VisitorsRowsTableTableManager(_db, _db.visitorsRows);
  $$SongBackgroundRowsTableTableManager get songBackgroundRows =>
      $$SongBackgroundRowsTableTableManager(_db, _db.songBackgroundRows);
  $$ServiceItemRowsTableTableManager get serviceItemRows =>
      $$ServiceItemRowsTableTableManager(_db, _db.serviceItemRows);
  $$SessionRowsTableTableManager get sessionRows =>
      $$SessionRowsTableTableManager(_db, _db.sessionRows);
}
