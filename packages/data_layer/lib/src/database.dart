import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'content_exam.dart';

part 'database.g.dart';

@DataClassName('ContentObject')
class ContentObjects extends Table {
  TextColumn get id => text()();
  TextColumn get objectType => text().nullable()(); // not really used yet
  TextColumn get kind => text().nullable()();
  TextColumn get payload => text()();
  TextColumn get versionTag => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OutboxEvent')
class OutboxEvents extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get objectId => text()();
  TextColumn get moduleType => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get durationMs => integer()();
  BoolColumn get isCorrect => boolean()();
  RealColumn get score => real()();
  TextColumn get meta => text().nullable()(); // JSON string

  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UserItemState')
class UserItemStates extends Table {
  TextColumn get id => text()(); // composite or uuid
  TextColumn get userId => text()();
  TextColumn get objectId => text()();
  RealColumn get masteryScore => real().withDefault(const Constant(0.0))();
  DateTimeColumn get nextReviewAt => dateTime().nullable()();
  IntColumn get consecutiveCorrects =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [ContentObjects, OutboxEvents, UserItemStates])
class ExamDatabase extends _$ExamDatabase {
  final ContentExam exam;
  ExamDatabase({this.exam = ContentExam.kaymakam})
    : super(_openConnection(exam));
  ExamDatabase.forTesting(
    QueryExecutor executor, {
    this.exam = ContentExam.kaymakam,
  }) : super(executor);

  @override
  int get schemaVersion => 4;

  Future<void> _createContentPackageStorage() => customStatement('''
    CREATE TABLE IF NOT EXISTS local_content_packages (
      package_id TEXT PRIMARY KEY, version INTEGER NOT NULL,
      checksum TEXT NOT NULL, created_at TEXT NOT NULL,
      installed_at TEXT NOT NULL, item_count INTEGER NOT NULL
    )
  ''');

  Future<void> _createStudyStorage() => customStatement('''
    CREATE TABLE IF NOT EXISTS local_study_entries (
      user_id TEXT NOT NULL, entry_key TEXT NOT NULL, payload TEXT NOT NULL,
      PRIMARY KEY (user_id, entry_key)
    )
  ''');

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createStudyStorage();
      await _createContentPackageStorage();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from == 1) {
        await m.createTable(userItemStates);
      }
      if (from < 3) await _createStudyStorage();
      if (from < 4) await _createContentPackageStorage();
    },
  );
}

LazyDatabase _openConnection(ContentExam exam) {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, exam.databaseFileName));
    return NativeDatabase.createInBackground(file);
  });
}
