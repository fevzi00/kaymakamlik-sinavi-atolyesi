// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ContentObjectsTable extends ContentObjects
    with TableInfo<$ContentObjectsTable, ContentObject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentObjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _objectTypeMeta = const VerificationMeta(
    'objectType',
  );
  @override
  late final GeneratedColumn<String> objectType = GeneratedColumn<String>(
    'object_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionTagMeta = const VerificationMeta(
    'versionTag',
  );
  @override
  late final GeneratedColumn<String> versionTag = GeneratedColumn<String>(
    'version_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    objectType,
    kind,
    payload,
    versionTag,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_objects';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentObject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('object_type')) {
      context.handle(
        _objectTypeMeta,
        objectType.isAcceptableOrUnknown(data['object_type']!, _objectTypeMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('version_tag')) {
      context.handle(
        _versionTagMeta,
        versionTag.isAcceptableOrUnknown(data['version_tag']!, _versionTagMeta),
      );
    } else if (isInserting) {
      context.missing(_versionTagMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContentObject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentObject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      objectType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}object_type'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      versionTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_tag'],
      )!,
    );
  }

  @override
  $ContentObjectsTable createAlias(String alias) {
    return $ContentObjectsTable(attachedDatabase, alias);
  }
}

class ContentObject extends DataClass implements Insertable<ContentObject> {
  final String id;
  final String? objectType;
  final String? kind;
  final String payload;
  final String versionTag;
  const ContentObject({
    required this.id,
    this.objectType,
    this.kind,
    required this.payload,
    required this.versionTag,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || objectType != null) {
      map['object_type'] = Variable<String>(objectType);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    map['payload'] = Variable<String>(payload);
    map['version_tag'] = Variable<String>(versionTag);
    return map;
  }

  ContentObjectsCompanion toCompanion(bool nullToAbsent) {
    return ContentObjectsCompanion(
      id: Value(id),
      objectType: objectType == null && nullToAbsent
          ? const Value.absent()
          : Value(objectType),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      payload: Value(payload),
      versionTag: Value(versionTag),
    );
  }

  factory ContentObject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentObject(
      id: serializer.fromJson<String>(json['id']),
      objectType: serializer.fromJson<String?>(json['objectType']),
      kind: serializer.fromJson<String?>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      versionTag: serializer.fromJson<String>(json['versionTag']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'objectType': serializer.toJson<String?>(objectType),
      'kind': serializer.toJson<String?>(kind),
      'payload': serializer.toJson<String>(payload),
      'versionTag': serializer.toJson<String>(versionTag),
    };
  }

  ContentObject copyWith({
    String? id,
    Value<String?> objectType = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    String? payload,
    String? versionTag,
  }) => ContentObject(
    id: id ?? this.id,
    objectType: objectType.present ? objectType.value : this.objectType,
    kind: kind.present ? kind.value : this.kind,
    payload: payload ?? this.payload,
    versionTag: versionTag ?? this.versionTag,
  );
  ContentObject copyWithCompanion(ContentObjectsCompanion data) {
    return ContentObject(
      id: data.id.present ? data.id.value : this.id,
      objectType: data.objectType.present
          ? data.objectType.value
          : this.objectType,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      versionTag: data.versionTag.present
          ? data.versionTag.value
          : this.versionTag,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentObject(')
          ..write('id: $id, ')
          ..write('objectType: $objectType, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('versionTag: $versionTag')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, objectType, kind, payload, versionTag);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentObject &&
          other.id == this.id &&
          other.objectType == this.objectType &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.versionTag == this.versionTag);
}

class ContentObjectsCompanion extends UpdateCompanion<ContentObject> {
  final Value<String> id;
  final Value<String?> objectType;
  final Value<String?> kind;
  final Value<String> payload;
  final Value<String> versionTag;
  final Value<int> rowid;
  const ContentObjectsCompanion({
    this.id = const Value.absent(),
    this.objectType = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.versionTag = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentObjectsCompanion.insert({
    required String id,
    this.objectType = const Value.absent(),
    this.kind = const Value.absent(),
    required String payload,
    required String versionTag,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload),
       versionTag = Value(versionTag);
  static Insertable<ContentObject> custom({
    Expression<String>? id,
    Expression<String>? objectType,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<String>? versionTag,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (objectType != null) 'object_type': objectType,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (versionTag != null) 'version_tag': versionTag,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentObjectsCompanion copyWith({
    Value<String>? id,
    Value<String?>? objectType,
    Value<String?>? kind,
    Value<String>? payload,
    Value<String>? versionTag,
    Value<int>? rowid,
  }) {
    return ContentObjectsCompanion(
      id: id ?? this.id,
      objectType: objectType ?? this.objectType,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      versionTag: versionTag ?? this.versionTag,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (objectType.present) {
      map['object_type'] = Variable<String>(objectType.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (versionTag.present) {
      map['version_tag'] = Variable<String>(versionTag.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentObjectsCompanion(')
          ..write('id: $id, ')
          ..write('objectType: $objectType, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('versionTag: $versionTag, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxEventsTable extends OutboxEvents
    with TableInfo<$OutboxEventsTable, OutboxEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _objectIdMeta = const VerificationMeta(
    'objectId',
  );
  @override
  late final GeneratedColumn<String> objectId = GeneratedColumn<String>(
    'object_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleTypeMeta = const VerificationMeta(
    'moduleType',
  );
  @override
  late final GeneratedColumn<String> moduleType = GeneratedColumn<String>(
    'module_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metaMeta = const VerificationMeta('meta');
  @override
  late final GeneratedColumn<String> meta = GeneratedColumn<String>(
    'meta',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    objectId,
    moduleType,
    createdAt,
    durationMs,
    isCorrect,
    score,
    meta,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('object_id')) {
      context.handle(
        _objectIdMeta,
        objectId.isAcceptableOrUnknown(data['object_id']!, _objectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_objectIdMeta);
    }
    if (data.containsKey('module_type')) {
      context.handle(
        _moduleTypeMeta,
        moduleType.isAcceptableOrUnknown(data['module_type']!, _moduleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleTypeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('meta')) {
      context.handle(
        _metaMeta,
        meta.isAcceptableOrUnknown(data['meta']!, _metaMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      objectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}object_id'],
      )!,
      moduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_type'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      meta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta'],
      ),
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $OutboxEventsTable createAlias(String alias) {
    return $OutboxEventsTable(attachedDatabase, alias);
  }
}

class OutboxEvent extends DataClass implements Insertable<OutboxEvent> {
  final String id;
  final String userId;
  final String objectId;
  final String moduleType;
  final DateTime createdAt;
  final int durationMs;
  final bool isCorrect;
  final double score;
  final String? meta;
  final bool synced;
  const OutboxEvent({
    required this.id,
    required this.userId,
    required this.objectId,
    required this.moduleType,
    required this.createdAt,
    required this.durationMs,
    required this.isCorrect,
    required this.score,
    this.meta,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['object_id'] = Variable<String>(objectId);
    map['module_type'] = Variable<String>(moduleType);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['duration_ms'] = Variable<int>(durationMs);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['score'] = Variable<double>(score);
    if (!nullToAbsent || meta != null) {
      map['meta'] = Variable<String>(meta);
    }
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  OutboxEventsCompanion toCompanion(bool nullToAbsent) {
    return OutboxEventsCompanion(
      id: Value(id),
      userId: Value(userId),
      objectId: Value(objectId),
      moduleType: Value(moduleType),
      createdAt: Value(createdAt),
      durationMs: Value(durationMs),
      isCorrect: Value(isCorrect),
      score: Value(score),
      meta: meta == null && nullToAbsent ? const Value.absent() : Value(meta),
      synced: Value(synced),
    );
  }

  factory OutboxEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEvent(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      objectId: serializer.fromJson<String>(json['objectId']),
      moduleType: serializer.fromJson<String>(json['moduleType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      score: serializer.fromJson<double>(json['score']),
      meta: serializer.fromJson<String?>(json['meta']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'objectId': serializer.toJson<String>(objectId),
      'moduleType': serializer.toJson<String>(moduleType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'durationMs': serializer.toJson<int>(durationMs),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'score': serializer.toJson<double>(score),
      'meta': serializer.toJson<String?>(meta),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  OutboxEvent copyWith({
    String? id,
    String? userId,
    String? objectId,
    String? moduleType,
    DateTime? createdAt,
    int? durationMs,
    bool? isCorrect,
    double? score,
    Value<String?> meta = const Value.absent(),
    bool? synced,
  }) => OutboxEvent(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    objectId: objectId ?? this.objectId,
    moduleType: moduleType ?? this.moduleType,
    createdAt: createdAt ?? this.createdAt,
    durationMs: durationMs ?? this.durationMs,
    isCorrect: isCorrect ?? this.isCorrect,
    score: score ?? this.score,
    meta: meta.present ? meta.value : this.meta,
    synced: synced ?? this.synced,
  );
  OutboxEvent copyWithCompanion(OutboxEventsCompanion data) {
    return OutboxEvent(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      objectId: data.objectId.present ? data.objectId.value : this.objectId,
      moduleType: data.moduleType.present
          ? data.moduleType.value
          : this.moduleType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      score: data.score.present ? data.score.value : this.score,
      meta: data.meta.present ? data.meta.value : this.meta,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEvent(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('objectId: $objectId, ')
          ..write('moduleType: $moduleType, ')
          ..write('createdAt: $createdAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('score: $score, ')
          ..write('meta: $meta, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    objectId,
    moduleType,
    createdAt,
    durationMs,
    isCorrect,
    score,
    meta,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEvent &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.objectId == this.objectId &&
          other.moduleType == this.moduleType &&
          other.createdAt == this.createdAt &&
          other.durationMs == this.durationMs &&
          other.isCorrect == this.isCorrect &&
          other.score == this.score &&
          other.meta == this.meta &&
          other.synced == this.synced);
}

class OutboxEventsCompanion extends UpdateCompanion<OutboxEvent> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> objectId;
  final Value<String> moduleType;
  final Value<DateTime> createdAt;
  final Value<int> durationMs;
  final Value<bool> isCorrect;
  final Value<double> score;
  final Value<String?> meta;
  final Value<bool> synced;
  final Value<int> rowid;
  const OutboxEventsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.objectId = const Value.absent(),
    this.moduleType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.score = const Value.absent(),
    this.meta = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxEventsCompanion.insert({
    required String id,
    required String userId,
    required String objectId,
    required String moduleType,
    required DateTime createdAt,
    required int durationMs,
    required bool isCorrect,
    required double score,
    this.meta = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       objectId = Value(objectId),
       moduleType = Value(moduleType),
       createdAt = Value(createdAt),
       durationMs = Value(durationMs),
       isCorrect = Value(isCorrect),
       score = Value(score);
  static Insertable<OutboxEvent> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? objectId,
    Expression<String>? moduleType,
    Expression<DateTime>? createdAt,
    Expression<int>? durationMs,
    Expression<bool>? isCorrect,
    Expression<double>? score,
    Expression<String>? meta,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (objectId != null) 'object_id': objectId,
      if (moduleType != null) 'module_type': moduleType,
      if (createdAt != null) 'created_at': createdAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (score != null) 'score': score,
      if (meta != null) 'meta': meta,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? objectId,
    Value<String>? moduleType,
    Value<DateTime>? createdAt,
    Value<int>? durationMs,
    Value<bool>? isCorrect,
    Value<double>? score,
    Value<String?>? meta,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return OutboxEventsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      objectId: objectId ?? this.objectId,
      moduleType: moduleType ?? this.moduleType,
      createdAt: createdAt ?? this.createdAt,
      durationMs: durationMs ?? this.durationMs,
      isCorrect: isCorrect ?? this.isCorrect,
      score: score ?? this.score,
      meta: meta ?? this.meta,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (objectId.present) {
      map['object_id'] = Variable<String>(objectId.value);
    }
    if (moduleType.present) {
      map['module_type'] = Variable<String>(moduleType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (meta.present) {
      map['meta'] = Variable<String>(meta.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEventsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('objectId: $objectId, ')
          ..write('moduleType: $moduleType, ')
          ..write('createdAt: $createdAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('score: $score, ')
          ..write('meta: $meta, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserItemStatesTable extends UserItemStates
    with TableInfo<$UserItemStatesTable, UserItemState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserItemStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _objectIdMeta = const VerificationMeta(
    'objectId',
  );
  @override
  late final GeneratedColumn<String> objectId = GeneratedColumn<String>(
    'object_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _masteryScoreMeta = const VerificationMeta(
    'masteryScore',
  );
  @override
  late final GeneratedColumn<double> masteryScore = GeneratedColumn<double>(
    'mastery_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _nextReviewAtMeta = const VerificationMeta(
    'nextReviewAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextReviewAt = GeneratedColumn<DateTime>(
    'next_review_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _consecutiveCorrectsMeta =
      const VerificationMeta('consecutiveCorrects');
  @override
  late final GeneratedColumn<int> consecutiveCorrects = GeneratedColumn<int>(
    'consecutive_corrects',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    objectId,
    masteryScore,
    nextReviewAt,
    consecutiveCorrects,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_item_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserItemState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('object_id')) {
      context.handle(
        _objectIdMeta,
        objectId.isAcceptableOrUnknown(data['object_id']!, _objectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_objectIdMeta);
    }
    if (data.containsKey('mastery_score')) {
      context.handle(
        _masteryScoreMeta,
        masteryScore.isAcceptableOrUnknown(
          data['mastery_score']!,
          _masteryScoreMeta,
        ),
      );
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
        _nextReviewAtMeta,
        nextReviewAt.isAcceptableOrUnknown(
          data['next_review_at']!,
          _nextReviewAtMeta,
        ),
      );
    }
    if (data.containsKey('consecutive_corrects')) {
      context.handle(
        _consecutiveCorrectsMeta,
        consecutiveCorrects.isAcceptableOrUnknown(
          data['consecutive_corrects']!,
          _consecutiveCorrectsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserItemState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserItemState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      objectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}object_id'],
      )!,
      masteryScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mastery_score'],
      )!,
      nextReviewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_review_at'],
      ),
      consecutiveCorrects: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_corrects'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserItemStatesTable createAlias(String alias) {
    return $UserItemStatesTable(attachedDatabase, alias);
  }
}

class UserItemState extends DataClass implements Insertable<UserItemState> {
  final String id;
  final String userId;
  final String objectId;
  final double masteryScore;
  final DateTime? nextReviewAt;
  final int consecutiveCorrects;
  final DateTime updatedAt;
  const UserItemState({
    required this.id,
    required this.userId,
    required this.objectId,
    required this.masteryScore,
    this.nextReviewAt,
    required this.consecutiveCorrects,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['object_id'] = Variable<String>(objectId);
    map['mastery_score'] = Variable<double>(masteryScore);
    if (!nullToAbsent || nextReviewAt != null) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt);
    }
    map['consecutive_corrects'] = Variable<int>(consecutiveCorrects);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserItemStatesCompanion toCompanion(bool nullToAbsent) {
    return UserItemStatesCompanion(
      id: Value(id),
      userId: Value(userId),
      objectId: Value(objectId),
      masteryScore: Value(masteryScore),
      nextReviewAt: nextReviewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewAt),
      consecutiveCorrects: Value(consecutiveCorrects),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserItemState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserItemState(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      objectId: serializer.fromJson<String>(json['objectId']),
      masteryScore: serializer.fromJson<double>(json['masteryScore']),
      nextReviewAt: serializer.fromJson<DateTime?>(json['nextReviewAt']),
      consecutiveCorrects: serializer.fromJson<int>(
        json['consecutiveCorrects'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'objectId': serializer.toJson<String>(objectId),
      'masteryScore': serializer.toJson<double>(masteryScore),
      'nextReviewAt': serializer.toJson<DateTime?>(nextReviewAt),
      'consecutiveCorrects': serializer.toJson<int>(consecutiveCorrects),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserItemState copyWith({
    String? id,
    String? userId,
    String? objectId,
    double? masteryScore,
    Value<DateTime?> nextReviewAt = const Value.absent(),
    int? consecutiveCorrects,
    DateTime? updatedAt,
  }) => UserItemState(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    objectId: objectId ?? this.objectId,
    masteryScore: masteryScore ?? this.masteryScore,
    nextReviewAt: nextReviewAt.present ? nextReviewAt.value : this.nextReviewAt,
    consecutiveCorrects: consecutiveCorrects ?? this.consecutiveCorrects,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserItemState copyWithCompanion(UserItemStatesCompanion data) {
    return UserItemState(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      objectId: data.objectId.present ? data.objectId.value : this.objectId,
      masteryScore: data.masteryScore.present
          ? data.masteryScore.value
          : this.masteryScore,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
      consecutiveCorrects: data.consecutiveCorrects.present
          ? data.consecutiveCorrects.value
          : this.consecutiveCorrects,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserItemState(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('objectId: $objectId, ')
          ..write('masteryScore: $masteryScore, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('consecutiveCorrects: $consecutiveCorrects, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    objectId,
    masteryScore,
    nextReviewAt,
    consecutiveCorrects,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserItemState &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.objectId == this.objectId &&
          other.masteryScore == this.masteryScore &&
          other.nextReviewAt == this.nextReviewAt &&
          other.consecutiveCorrects == this.consecutiveCorrects &&
          other.updatedAt == this.updatedAt);
}

class UserItemStatesCompanion extends UpdateCompanion<UserItemState> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> objectId;
  final Value<double> masteryScore;
  final Value<DateTime?> nextReviewAt;
  final Value<int> consecutiveCorrects;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserItemStatesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.objectId = const Value.absent(),
    this.masteryScore = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.consecutiveCorrects = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserItemStatesCompanion.insert({
    required String id,
    required String userId,
    required String objectId,
    this.masteryScore = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.consecutiveCorrects = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       objectId = Value(objectId),
       updatedAt = Value(updatedAt);
  static Insertable<UserItemState> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? objectId,
    Expression<double>? masteryScore,
    Expression<DateTime>? nextReviewAt,
    Expression<int>? consecutiveCorrects,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (objectId != null) 'object_id': objectId,
      if (masteryScore != null) 'mastery_score': masteryScore,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (consecutiveCorrects != null)
        'consecutive_corrects': consecutiveCorrects,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserItemStatesCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? objectId,
    Value<double>? masteryScore,
    Value<DateTime?>? nextReviewAt,
    Value<int>? consecutiveCorrects,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserItemStatesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      objectId: objectId ?? this.objectId,
      masteryScore: masteryScore ?? this.masteryScore,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      consecutiveCorrects: consecutiveCorrects ?? this.consecutiveCorrects,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (objectId.present) {
      map['object_id'] = Variable<String>(objectId.value);
    }
    if (masteryScore.present) {
      map['mastery_score'] = Variable<double>(masteryScore.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt.value);
    }
    if (consecutiveCorrects.present) {
      map['consecutive_corrects'] = Variable<int>(consecutiveCorrects.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserItemStatesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('objectId: $objectId, ')
          ..write('masteryScore: $masteryScore, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('consecutiveCorrects: $consecutiveCorrects, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ExamDatabase extends GeneratedDatabase {
  _$ExamDatabase(QueryExecutor e) : super(e);
  $ExamDatabaseManager get managers => $ExamDatabaseManager(this);
  late final $ContentObjectsTable contentObjects = $ContentObjectsTable(this);
  late final $OutboxEventsTable outboxEvents = $OutboxEventsTable(this);
  late final $UserItemStatesTable userItemStates = $UserItemStatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    contentObjects,
    outboxEvents,
    userItemStates,
  ];
}

typedef $$ContentObjectsTableCreateCompanionBuilder =
    ContentObjectsCompanion Function({
      required String id,
      Value<String?> objectType,
      Value<String?> kind,
      required String payload,
      required String versionTag,
      Value<int> rowid,
    });
typedef $$ContentObjectsTableUpdateCompanionBuilder =
    ContentObjectsCompanion Function({
      Value<String> id,
      Value<String?> objectType,
      Value<String?> kind,
      Value<String> payload,
      Value<String> versionTag,
      Value<int> rowid,
    });

class $$ContentObjectsTableFilterComposer
    extends Composer<_$ExamDatabase, $ContentObjectsTable> {
  $$ContentObjectsTableFilterComposer({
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

  ColumnFilters<String> get objectType => $composableBuilder(
    column: $table.objectType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionTag => $composableBuilder(
    column: $table.versionTag,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContentObjectsTableOrderingComposer
    extends Composer<_$ExamDatabase, $ContentObjectsTable> {
  $$ContentObjectsTableOrderingComposer({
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

  ColumnOrderings<String> get objectType => $composableBuilder(
    column: $table.objectType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionTag => $composableBuilder(
    column: $table.versionTag,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentObjectsTableAnnotationComposer
    extends Composer<_$ExamDatabase, $ContentObjectsTable> {
  $$ContentObjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get objectType => $composableBuilder(
    column: $table.objectType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get versionTag => $composableBuilder(
    column: $table.versionTag,
    builder: (column) => column,
  );
}

class $$ContentObjectsTableTableManager
    extends
        RootTableManager<
          _$ExamDatabase,
          $ContentObjectsTable,
          ContentObject,
          $$ContentObjectsTableFilterComposer,
          $$ContentObjectsTableOrderingComposer,
          $$ContentObjectsTableAnnotationComposer,
          $$ContentObjectsTableCreateCompanionBuilder,
          $$ContentObjectsTableUpdateCompanionBuilder,
          (
            ContentObject,
            BaseReferences<_$ExamDatabase, $ContentObjectsTable, ContentObject>,
          ),
          ContentObject,
          PrefetchHooks Function()
        > {
  $$ContentObjectsTableTableManager(
    _$ExamDatabase db,
    $ContentObjectsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentObjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentObjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentObjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> objectType = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> versionTag = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentObjectsCompanion(
                id: id,
                objectType: objectType,
                kind: kind,
                payload: payload,
                versionTag: versionTag,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> objectType = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                required String payload,
                required String versionTag,
                Value<int> rowid = const Value.absent(),
              }) => ContentObjectsCompanion.insert(
                id: id,
                objectType: objectType,
                kind: kind,
                payload: payload,
                versionTag: versionTag,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentObjectsTable, ContentObject>(table),
                  BaseReferences<
                    _$ExamDatabase,
                    $ContentObjectsTable,
                    ContentObject
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContentObjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$ExamDatabase,
      $ContentObjectsTable,
      ContentObject,
      $$ContentObjectsTableFilterComposer,
      $$ContentObjectsTableOrderingComposer,
      $$ContentObjectsTableAnnotationComposer,
      $$ContentObjectsTableCreateCompanionBuilder,
      $$ContentObjectsTableUpdateCompanionBuilder,
      (
        ContentObject,
        BaseReferences<_$ExamDatabase, $ContentObjectsTable, ContentObject>,
      ),
      ContentObject,
      PrefetchHooks Function()
    >;
typedef $$OutboxEventsTableCreateCompanionBuilder =
    OutboxEventsCompanion Function({
      required String id,
      required String userId,
      required String objectId,
      required String moduleType,
      required DateTime createdAt,
      required int durationMs,
      required bool isCorrect,
      required double score,
      Value<String?> meta,
      Value<bool> synced,
      Value<int> rowid,
    });
typedef $$OutboxEventsTableUpdateCompanionBuilder =
    OutboxEventsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> objectId,
      Value<String> moduleType,
      Value<DateTime> createdAt,
      Value<int> durationMs,
      Value<bool> isCorrect,
      Value<double> score,
      Value<String?> meta,
      Value<bool> synced,
      Value<int> rowid,
    });

class $$OutboxEventsTableFilterComposer
    extends Composer<_$ExamDatabase, $OutboxEventsTable> {
  $$OutboxEventsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get objectId => $composableBuilder(
    column: $table.objectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEventsTableOrderingComposer
    extends Composer<_$ExamDatabase, $OutboxEventsTable> {
  $$OutboxEventsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get objectId => $composableBuilder(
    column: $table.objectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meta => $composableBuilder(
    column: $table.meta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEventsTableAnnotationComposer
    extends Composer<_$ExamDatabase, $OutboxEventsTable> {
  $$OutboxEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get objectId =>
      $composableBuilder(column: $table.objectId, builder: (column) => column);

  GeneratedColumn<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get meta =>
      $composableBuilder(column: $table.meta, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$OutboxEventsTableTableManager
    extends
        RootTableManager<
          _$ExamDatabase,
          $OutboxEventsTable,
          OutboxEvent,
          $$OutboxEventsTableFilterComposer,
          $$OutboxEventsTableOrderingComposer,
          $$OutboxEventsTableAnnotationComposer,
          $$OutboxEventsTableCreateCompanionBuilder,
          $$OutboxEventsTableUpdateCompanionBuilder,
          (
            OutboxEvent,
            BaseReferences<_$ExamDatabase, $OutboxEventsTable, OutboxEvent>,
          ),
          OutboxEvent,
          PrefetchHooks Function()
        > {
  $$OutboxEventsTableTableManager(_$ExamDatabase db, $OutboxEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> objectId = const Value.absent(),
                Value<String> moduleType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<String?> meta = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEventsCompanion(
                id: id,
                userId: userId,
                objectId: objectId,
                moduleType: moduleType,
                createdAt: createdAt,
                durationMs: durationMs,
                isCorrect: isCorrect,
                score: score,
                meta: meta,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String objectId,
                required String moduleType,
                required DateTime createdAt,
                required int durationMs,
                required bool isCorrect,
                required double score,
                Value<String?> meta = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxEventsCompanion.insert(
                id: id,
                userId: userId,
                objectId: objectId,
                moduleType: moduleType,
                createdAt: createdAt,
                durationMs: durationMs,
                isCorrect: isCorrect,
                score: score,
                meta: meta,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEventsTable, OutboxEvent>(table),
                  BaseReferences<
                    _$ExamDatabase,
                    $OutboxEventsTable,
                    OutboxEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$ExamDatabase,
      $OutboxEventsTable,
      OutboxEvent,
      $$OutboxEventsTableFilterComposer,
      $$OutboxEventsTableOrderingComposer,
      $$OutboxEventsTableAnnotationComposer,
      $$OutboxEventsTableCreateCompanionBuilder,
      $$OutboxEventsTableUpdateCompanionBuilder,
      (
        OutboxEvent,
        BaseReferences<_$ExamDatabase, $OutboxEventsTable, OutboxEvent>,
      ),
      OutboxEvent,
      PrefetchHooks Function()
    >;
typedef $$UserItemStatesTableCreateCompanionBuilder =
    UserItemStatesCompanion Function({
      required String id,
      required String userId,
      required String objectId,
      Value<double> masteryScore,
      Value<DateTime?> nextReviewAt,
      Value<int> consecutiveCorrects,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserItemStatesTableUpdateCompanionBuilder =
    UserItemStatesCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> objectId,
      Value<double> masteryScore,
      Value<DateTime?> nextReviewAt,
      Value<int> consecutiveCorrects,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserItemStatesTableFilterComposer
    extends Composer<_$ExamDatabase, $UserItemStatesTable> {
  $$UserItemStatesTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get objectId => $composableBuilder(
    column: $table.objectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get masteryScore => $composableBuilder(
    column: $table.masteryScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consecutiveCorrects => $composableBuilder(
    column: $table.consecutiveCorrects,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserItemStatesTableOrderingComposer
    extends Composer<_$ExamDatabase, $UserItemStatesTable> {
  $$UserItemStatesTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get objectId => $composableBuilder(
    column: $table.objectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get masteryScore => $composableBuilder(
    column: $table.masteryScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consecutiveCorrects => $composableBuilder(
    column: $table.consecutiveCorrects,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserItemStatesTableAnnotationComposer
    extends Composer<_$ExamDatabase, $UserItemStatesTable> {
  $$UserItemStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get objectId =>
      $composableBuilder(column: $table.objectId, builder: (column) => column);

  GeneratedColumn<double> get masteryScore => $composableBuilder(
    column: $table.masteryScore,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextReviewAt => $composableBuilder(
    column: $table.nextReviewAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get consecutiveCorrects => $composableBuilder(
    column: $table.consecutiveCorrects,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserItemStatesTableTableManager
    extends
        RootTableManager<
          _$ExamDatabase,
          $UserItemStatesTable,
          UserItemState,
          $$UserItemStatesTableFilterComposer,
          $$UserItemStatesTableOrderingComposer,
          $$UserItemStatesTableAnnotationComposer,
          $$UserItemStatesTableCreateCompanionBuilder,
          $$UserItemStatesTableUpdateCompanionBuilder,
          (
            UserItemState,
            BaseReferences<_$ExamDatabase, $UserItemStatesTable, UserItemState>,
          ),
          UserItemState,
          PrefetchHooks Function()
        > {
  $$UserItemStatesTableTableManager(
    _$ExamDatabase db,
    $UserItemStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserItemStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserItemStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserItemStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> objectId = const Value.absent(),
                Value<double> masteryScore = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
                Value<int> consecutiveCorrects = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserItemStatesCompanion(
                id: id,
                userId: userId,
                objectId: objectId,
                masteryScore: masteryScore,
                nextReviewAt: nextReviewAt,
                consecutiveCorrects: consecutiveCorrects,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String objectId,
                Value<double> masteryScore = const Value.absent(),
                Value<DateTime?> nextReviewAt = const Value.absent(),
                Value<int> consecutiveCorrects = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserItemStatesCompanion.insert(
                id: id,
                userId: userId,
                objectId: objectId,
                masteryScore: masteryScore,
                nextReviewAt: nextReviewAt,
                consecutiveCorrects: consecutiveCorrects,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserItemStatesTable, UserItemState>(table),
                  BaseReferences<
                    _$ExamDatabase,
                    $UserItemStatesTable,
                    UserItemState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserItemStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$ExamDatabase,
      $UserItemStatesTable,
      UserItemState,
      $$UserItemStatesTableFilterComposer,
      $$UserItemStatesTableOrderingComposer,
      $$UserItemStatesTableAnnotationComposer,
      $$UserItemStatesTableCreateCompanionBuilder,
      $$UserItemStatesTableUpdateCompanionBuilder,
      (
        UserItemState,
        BaseReferences<_$ExamDatabase, $UserItemStatesTable, UserItemState>,
      ),
      UserItemState,
      PrefetchHooks Function()
    >;

class $ExamDatabaseManager {
  final _$ExamDatabase _db;
  $ExamDatabaseManager(this._db);
  $$ContentObjectsTableTableManager get contentObjects =>
      $$ContentObjectsTableTableManager(_db, _db.contentObjects);
  $$OutboxEventsTableTableManager get outboxEvents =>
      $$OutboxEventsTableTableManager(_db, _db.outboxEvents);
  $$UserItemStatesTableTableManager get userItemStates =>
      $$UserItemStatesTableTableManager(_db, _db.userItemStates);
}
