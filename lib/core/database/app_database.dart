import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Alarms extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();
  TextColumn get weekdaysCsv => text().withDefault(const Constant(''))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class HabitEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  TextColumn get localDay => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get context => text().nullable()();
  TextColumn get finger => text().nullable()();
  TextColumn get detail => text().nullable()();
  TextColumn get replacementKey => text().nullable().unique()();
}

@DriftDatabase(tables: [Alarms, HabitEvents])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) await migrator.createTable(habitEvents);
        },
      );

  Stream<List<Alarm>> watchAlarms() {
    return (select(alarms)
          ..orderBy([
            (t) => OrderingTerm.asc(t.hour),
            (t) => OrderingTerm.asc(t.minute),
          ]))
        .watch();
  }

  Future<void> upsertAlarm(AlarmsCompanion entry) {
    return into(alarms).insertOnConflictUpdate(entry);
  }

  Future<int> deleteAlarmById(String id) {
    return (delete(alarms)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<HabitEvent>> watchHabitEvents() => select(habitEvents).watch();

  Future<List<HabitEvent>> readHabitEvents() => select(habitEvents).get();

  Future<void> recordHabitEvent(HabitEventsCompanion entry) async {
    final replacementKey = entry.replacementKey.value;
    if (replacementKey == null) {
      await into(habitEvents).insert(entry);
      return;
    }

    await into(habitEvents).insert(
      entry,
      onConflict: DoUpdate(
        (_) => entry,
        target: [habitEvents.replacementKey],
      ),
    );
  }

  Future<int> deleteFingerPhotoLink(String finger, String photo) {
    return (delete(habitEvents)
          ..where((table) =>
              table.kind.equals('fingerPhoto') &
              table.finger.equals(finger) &
              table.detail.equals(photo)))
        .go();
  }

  Future<int> clearHabitEvents() => delete(habitEvents).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_database.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final alarmsStreamProvider = StreamProvider<List<Alarm>>((ref) {
  return ref.watch(appDatabaseProvider).watchAlarms();
});
